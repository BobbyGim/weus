import "package:flutter_hooks/flutter_hooks.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// QT·PBS 탭. 위 탭으로 둘 중 하나를 고르고, 기본은 QT.
class DevotionPage extends HookWidget {
  const DevotionPage({super.key, this.pbs = false});

  /// true면 PBS 탭을 보여 준다 (`/devotion?tab=pbs`).
  final bool pbs;

  @override
  Widget build(BuildContext context) {
    final page = useDevotionPage(pbs: pbs);

    return Stack(
      children: [
        Positioned.fill(
          child: Column(
            children: [
              TabBar(
                controller: page.tabs,
                // 눌러도 배경색이 바뀌지 않고, 밑줄은 탭 칸 너비만큼.
                overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                splashFactory: NoSplash.splashFactory,
                indicatorSize: TabBarIndicatorSize.tab,
                tabs: const [
                  Tab(text: "QT"),

                  Tab(text: "PBS"),
                ],
              ),

              // shortcut: 저장소(테이블·repository)가 아직 없어 빈 화면만 보인다, 저장을 만들면 VM으로 목록을 불러온다
              Expanded(
                child: TabBarView(
                  controller: page.tabs,
                  children: const [
                    DevotionEmpty(label: "QT", icon: LucideIcons.bookOpen),

                    DevotionEmpty(label: "PBS", icon: LucideIcons.bookOpenText),
                  ],
                ),
              ),
            ],
          ),
        ),

        Positioned(
          right: AppSpacing.lg,
          bottom: AppSpacing.lg,
          child: AppFab(
            icon: LucideIcons.plus,
            tooltip: "${page.label} 작성",
            onPressed: page.write,
          ),
        ),
      ],
    );
  }
}
