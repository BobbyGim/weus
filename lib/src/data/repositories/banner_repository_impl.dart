import "package:riverpod_annotation/riverpod_annotation.dart";

import "package:weus/src/domain/domain.dart";

import "../network/network.dart";

part "banner_repository_impl.g.dart";

/// GET /banners. 노출 기간 밖의 배너는 서버가 거른다.
class BannerRepositoryImpl implements BannerRepository {
  const BannerRepositoryImpl(this._api);

  final ApiClient _api;

  @override
  Future<List<HomeBanner>> fetchHomeBanners() async => [
    for (final row in await _api.get("/banners") as List)
      (imageUrl: row["imageUrl"] as String, linkUrl: row["linkUrl"] as String?),
  ];
}

@Riverpod(keepAlive: true)
BannerRepository bannerRepository(Ref ref) =>
    BannerRepositoryImpl(ref.watch(apiClientProvider));
