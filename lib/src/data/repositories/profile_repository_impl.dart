import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "profile_repository_impl.g.dart";

/// GET /me/profile.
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
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) =>
    ProfileRepositoryImpl(ref.watch(apiClientProvider));
