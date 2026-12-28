import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// 홈: 배너, QT·PBS 쓰기(완료 여부), 이번 주 PBS 본문, 바로가기 순서.
class HomePage extends HookConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:writes, :pbsWeek, :menus) = useHomePage(ref);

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
                          done: w.done,
                          onTap: w.onTap,
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // 불러오는 동안에도 카드는 다른 카드와 같이 나오고, 글자 자리만 회색 막대로 둔다.
            if (pbsWeek != null)
              AppEntrance(
                index: 2,
                // QT·PBS 카드 바로 아래에 붙여 한 묶음처럼 보이게 한다.
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    0,
                  ),
                  child: HomePbsWeek(
                    passage: pbsWeek.passage,
                    period: pbsWeek.period,
                  ),
                ),
              ),

            AppEntrance(
              index: 3,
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
