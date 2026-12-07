import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "prayer_repository_impl.g.dart";

/// PUT /me/prayers/:clientId.
class PrayerRepositoryImpl implements PrayerRepository {
  const PrayerRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<void> saveSeconds(String sessionId, int seconds) =>
      _api.put("/me/prayers/$sessionId", body: {"seconds": seconds});
}

@Riverpod(keepAlive: true)
PrayerRepository prayerRepository(Ref ref) =>
    PrayerRepositoryImpl(ref.watch(apiClientProvider));
