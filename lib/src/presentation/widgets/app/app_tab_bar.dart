import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "app_tab_bar_item.dart";

/// 화면 아래에 떠 있는 캡슐 모양 탭 바 (iOS 26 탭 바처럼). 흰 캡슐에 옅은 테두리와
/// 그림자, 고른 탭은 회색 알약(탭을 옮기면 알약이 따라 미끄러진다). 홈 인디케이터 위로 띄운다.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.tabs,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<({String label, IconData icon})> tabs;

  final int currentIndex;

  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      // 홈 인디케이터가 없는 기기에서도 캡슐이 바닥에 붙지 않게 최소 8.
      minimum: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          0,
        ),
        child: Container(
          height: 68,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: scheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(color: scheme.outlineVariant),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 24,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // 고른 탭 아래 회색 알약 하나가 새 탭으로 미끄러져 간다. 도중에 다른 탭을
              // 누르면 그 자리에서 방향을 바꾼다. 동작 줄이기 설정이면 바로 옮긴다.
              AnimatedAlign(
                alignment: Alignment(
                  tabs.length < 2
                      ? 0
                      : -1 + 2 * currentIndex / (tabs.length - 1),
                  0,
                ),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: FractionallySizedBox(
                  widthFactor: 1 / tabs.length,
                  heightFactor: 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                  ),
                ),
              ),

              Row(
                children: [
                  for (final (i, t) in tabs.indexed)
                    Expanded(
                      child: AppTabBarItem(
                        icon: t.icon,
                        label: t.label,
                        selected: i == currentIndex,
                        onTap: () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
