import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "auth_repository_impl.g.dart";

/// 서버의 /auth/* (Supabase Auth를 감싼다). 가입할 때 넘긴 name으로 DB 트리거가
/// profiles 행을 만든다. 받은 세션은 [ApiClient]가 보관한다.
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  bool get signedIn => _api.signedIn;

  @override
  Stream<bool> watchSignedIn() => _api.watchSignedIn();

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) => _guard(() async {
    final result = await _api.post(
      "/auth/signup",
      body: {"name": name, "email": email, "password": password},
    ) as Map<String, dynamic>;

    // 이메일 인증을 켜면 세션 없이 온다 (지금 프로젝트는 꺼져 있다).
    if (result["session"] case final Map<String, dynamic> session) {
      await _api.setSession(session);
    }
  });

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        final session = await _api.post(
          "/auth/login",
          body: {"email": email, "password": password},
        );

        await _api.setSession(session as Map<String, dynamic>);
      });

  // 서버 로그아웃이 실패해도(오프라인 등) 이 기기의 토큰은 지운다.
  @override
  Future<void> signOut() async {
    try {
      await _api.post("/auth/logout");
    } catch (_) {}

    await _api.setSession(null);
  }

  // DELETE /auth/me: 계정을 막고 모든 기기의 세션을 끊는다. 남은 accessToken은 여기서 지운다.
  @override
  Future<void> withdraw() async {
    await _api.delete("/auth/me");

    await _api.setSession(null);
  }
}

/// 서버 에러를 사용자에게 보여줄 [AuthFailure]로 바꾼다. 문구는 서버가 준다.
Future<void> _guard(Future<void> Function() call) async {
  try {
    await call();
  } on ApiException catch (e) {
    throw AuthFailure(switch (e.code) {
      // 이름·비밀번호 길이는 화면에서 거르므로 남는 건 이메일 형식이다.
      "validation_failed" => "이메일 형식이 맞지 않아요",
      _ when e.status >= 500 => "잠시 후 다시 시도해 주세요",
      _ => e.message,
    });
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) =>
    AuthRepositoryImpl(ref.watch(apiClientProvider));
