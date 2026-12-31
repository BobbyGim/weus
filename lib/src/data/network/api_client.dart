import "dart:async";
import "dart:convert";

import "package:dio/dio.dart";
import "package:flutter_secure_storage/flutter_secure_storage.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

part "api_client.g.dart";

/// 서버가 `{ success: false, error: { code, message } }`로 거절한 요청.
/// [message]는 사용자에게 그대로 보여줄 수 있는 한국어다.
class ApiException implements Exception {
  const ApiException(this.status, this.code, this.message);

  final int status;

  final String code;

  final String message;

  @override
  String toString() => "$status $code: $message";
}

/// weus_server(Nest) 호출. 응답 틀을 벗겨 `data`만 돌려주고, 실패하면
/// [ApiException]을 던진다 (연결 실패는 [DioException] 그대로).
/// 로그인 세션(서버의 AuthSession)을 안전한 저장소에 보관하고, accessToken이
/// 만료되기 전에 /auth/refresh로 갱신한다.
class ApiClient {
  ApiClient._(String baseUrl, this._storage, this._session)
    : _dio = Dio(BaseOptions(baseUrl: baseUrl));

  /// 저장해 둔 세션을 읽어 온다. bootstrap()에서 한 번 부른다.
  static Future<ApiClient> open(String baseUrl) async {
    const storage = FlutterSecureStorage();

    final saved = await storage.read(key: _sessionKey);

    return ApiClient._(
      baseUrl,
      storage,
      saved == null ? null : jsonDecode(saved) as Map<String, dynamic>,
    );
  }

  static const _sessionKey = "auth_session";

  final Dio _dio;

  final FlutterSecureStorage _storage;

  /// 서버의 AuthSession 그대로 (accessToken, refreshToken, expiresAt, user).
  Map<String, dynamic>? _session;

  final _sessionChanges = StreamController<bool>.broadcast();

  // refreshToken은 한 번 쓰면 바뀌어서, 동시에 갱신하지 않게 하나로 묶는다.
  Future<void>? _refreshing;

  bool get signedIn => _session != null;

  /// 지금 로그인 여부를 먼저 내보내고, 로그인·로그아웃할 때마다 다시 내보낸다.
  Stream<bool> watchSignedIn() async* {
    yield signedIn;

    yield* _sessionChanges.stream;
  }

  /// 로그인·가입·갱신 응답(AuthSession)을 저장한다. null이면 로그아웃.
  Future<void> setSession(Map<String, dynamic>? session) async {
    _session = session;

    if (session == null) {
      await _storage.delete(key: _sessionKey);
    } else {
      await _storage.write(key: _sessionKey, value: jsonEncode(session));
    }

    _sessionChanges.add(session != null);
  }

  Future<dynamic> get(String path, {Map<String, Object?>? query}) => _send(
    (auth) => _dio.get(path, queryParameters: _clean(query), options: auth),
  );

  Future<dynamic> post(String path, {Object? body}) =>
      _send((auth) => _dio.post(path, data: body, options: auth));

  Future<dynamic> patch(String path, {Object? body}) =>
      _send((auth) => _dio.patch(path, data: body, options: auth));

  Future<dynamic> put(String path, {Object? body}) =>
      _send((auth) => _dio.put(path, data: body, options: auth));

  Future<dynamic> delete(String path) =>
      _send((auth) => _dio.delete(path, options: auth));

  Future<dynamic> _send(
    Future<Response<dynamic>> Function(Options auth) request,
  ) async {
    if (_expiresSoon) await _refresh();

    try {
      return await _unwrap(() => request(_authOptions()));
    } on ApiException catch (e) {
      // 만료 시각 전에도 토큰이 무효일 수 있다 (서버에서 세션이 끝남). 한 번만 갱신해 다시.
      if (e.status != 401 || _session == null) rethrow;

      await _refresh();

      return _unwrap(() => request(_authOptions()));
    }
  }

  Options _authOptions() => Options(
    headers: {
      if (_session?["accessToken"] case final String token)
        "Authorization": "Bearer $token",
    },
  );

  bool get _expiresSoon {
    final expiresAt = _session?["expiresAt"] as String?;

    return expiresAt != null &&
        DateTime.parse(expiresAt)
            .isBefore(DateTime.now().add(const Duration(minutes: 1)));
  }

  Future<void> _refresh() =>
      _refreshing ??= _doRefresh().whenComplete(() => _refreshing = null);

  Future<void> _doRefresh() async {
    final refreshToken = _session?["refreshToken"];

    if (refreshToken == null) return;

    try {
      final session = await _unwrap(
        () => _dio.post("/auth/refresh", data: {"refreshToken": refreshToken}),
      );

      await setSession(session as Map<String, dynamic>);
    } on ApiException catch (e) {
      // refreshToken이 만료·무효면 로그아웃 (라우터가 로그인 화면으로 보낸다).
      // 그 밖의 실패(429, 5xx)는 세션을 두고 다음 요청에서 다시 갱신한다.
      if (e.code == "invalid_refresh_token") await setSession(null);
    }
  }
}

/// 응답 틀을 벗긴다. 서버가 거절했으면 [ApiException].
Future<dynamic> _unwrap(Future<Response<dynamic>> Function() request) async {
  try {
    return (await request()).data["data"];
  } on DioException catch (e) {
    final response = e.response;

    if (response == null) rethrow;

    // 프록시가 낸 502처럼 서버 틀이 아닌 응답도 같은 예외로.
    final body = response.data;

    final error = body is Map ? body["error"] as Map? : null;

    throw ApiException(
      response.statusCode ?? 0,
      error?["code"] as String? ?? "internal_error",
      error?["message"] as String? ?? "잠시 후 다시 시도해 주세요",
    );
  }
}

Map<String, Object?>? _clean(Map<String, Object?>? query) => query == null
    ? null
    : {for (final MapEntry(:key, :value) in query.entries) key: ?value};

/// provider가 실패했을 때 Riverpod이 다시 부를지 (ProviderScope의 retry). 기본값은 최대 10번이라 줄인다.
/// 서버가 답한 거절([ApiException]: 없는 글, 권한, 서버 오류)은 다시 보내도 같아서 부르지 않고,
/// 연결 실패([DioException])만 1초, 3초 뒤 두 번 더 부른다. 그 뒤로는 화면의 다시 시도로.
Duration? apiRetry(int retryCount, Object error) =>
    error is DioException && retryCount < 2
    ? Duration(seconds: retryCount == 0 ? 1 : 3)
    : null;

/// bootstrap()에서 [ApiClient.open]으로 만든 것을 넣어 준다.
@Riverpod(keepAlive: true)
ApiClient apiClient(Ref ref) =>
    throw UnimplementedError("bootstrap()에서 override한다");
