import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "profile_repository_impl.g.dart";

/// GET·PATCH /me/profile.
class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<Profile> fetchMine() async {
    final row = await _api.get("/me/profile") as Map<String, dynamic>;

    return (
      name: row["name"] as String,
      email: row["email"] as String,
      nickname: row["nickname"] as String,
    );
  }

  /// 서버가 업무 규칙으로 거절하면(4xx, 예: nickname_taken) 서버 문구 그대로
  /// [ProfileFailure]. 401·5xx는 그대로 올려 네트워크 오류처럼 다룬다.
  @override
  Future<void> updateNickname(String nickname) async {
    try {
      await _api.patch("/me/profile", body: {"nickname": nickname});
    } on ApiException catch (e) {
      if (e.status == 401 || e.status >= 500) rethrow;

      throw ProfileFailure(e.message);
    }
  }
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) =>
    ProfileRepositoryImpl(ref.watch(apiClientProvider));
