import "package:cached_network_image/cached_network_image.dart";
import "package:carousel_slider/carousel_slider.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "hooks/hooks.dart";

/// DB(banners)에서 불러온 2:1 홈 배너. 자동으로 넘어가고 이미지 위에 "1 / 3"이 보인다.
/// 누르면 배너의 링크로 이동한다. 불러오는 중이거나 못 불러오면 빈 자리를 유지하고,
/// 배너가 하나도 없을 때만 자리를 차지하지 않는다.
class HomeBannerCarousel extends HookConsumerWidget {
  const HomeBannerCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final banner = useHomeBannerCarousel(ref);

    final banners = banner.banners;

    final placeholder = ColoredBox(
      // 홈 바탕(surfaceContainer)과 구분되게 한 단계 진하게.
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );

    if (banners == null) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: banner.sidePadding),
        child: AspectRatio(
          aspectRatio: banner.imageAspectRatio,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: placeholder,
          ),
        ),
      );
    }

    if (banners.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: [
        CarouselSlider(
          carouselController: banner.controller,
          options: banner.options,
          items: [
            for (final (i, b) in banners.indexed)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: banner.sidePadding),
                // 배너 글자는 이미지 안에 있어 스크린 리더가 못 읽으니, 몇 번째 배너인지와
                // 누를 수 있는지라도 알린다.
                // shortcut: 배너 데이터에 제목(대체 텍스트)이 생기면 그걸 label로.
                child: Semantics(
                  button: b.linkUrl != null,
                  label: "배너 ${i + 1}/${banners.length}",
                  child: GestureDetector(
                    onTap: () => banner.onTap(b),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: b.imageUrl,
                        fit: BoxFit.cover,
                        width: .infinity,
                        // 받아지면 서서히 나타나지 않고 바로 보인다.
                        fadeInDuration: Duration.zero,
                        fadeOutDuration: Duration.zero,
                        placeholder: (_, _) => placeholder,
                        errorWidget: (_, _, _) => placeholder,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),

        Positioned(
          right: banner.sidePadding + 12,
          bottom: 12,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text.rich(
              TextSpan(
                text: "${banner.current + 1}",
                style: const TextStyle(fontWeight: FontWeight.w700),
                children: [
                  TextSpan(
                    text: " / ${banners.length}",
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
