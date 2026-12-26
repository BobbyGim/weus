import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// 홈: 배너, QT·PBS 쓰기, 바로가기 순서.
class HomePage extends HookWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final (:menus, :writes) = useHomePage();

    // iOS 그룹 화면처럼 옅은 회색(systemGray6) 바탕에 흰 카드로 대비를 준다.
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      body: TabScrollReset(
        path: "/",
        child: ListView(
          children: [
            const AppHeader(),

            const SizedBox(height: AppSpacing.sm),

            const AppEntrance(child: HomeBannerCarousel()),

            AppEntrance(
              index: 1,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.xxl,
                  AppSpacing.lg,
                  0,
                ),
                // QT·PBS 카드를 한 줄에 반씩 나란히 둔다. 카드 사이 간격은 위아래·양옆 모두 12(md).
                child: Row(
                  spacing: AppSpacing.md,
                  children: [
                    for (final w in writes)
                      Expanded(
                        child: HomeWriteCard(
                          icon: w.icon,
                          label: w.label,
                          caption: w.caption,
                          onTap: w.onTap,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            AppEntrance(
              index: 2,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.xxl,
                ),
                child: HomeQuickMenu(
                  items: [
                    for (final m in menus)
                      HomeQuickMenuItem(
                        icon: m.icon,
                        label: m.label,
                        onTap: m.onTap,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
