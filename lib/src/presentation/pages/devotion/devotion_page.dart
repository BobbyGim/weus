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
        // 로고 헤더는 목록과 같이 올라가 사라지고, QT/PBS 탭 줄은 맨 위에 붙어 남는다.
        Positioned.fill(
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              const SliverToBoxAdapter(child: AppHeader()),

              // 붙어 남는 탭 줄만큼 아래 목록이 밀리게 (SliverOverlapInjector와 짝).
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(
                  context,
                ),
                sliver: SliverAppBar(
                  pinned: true,
                  primary: false,
                  automaticallyImplyLeading: false,
                  toolbarHeight: 0,
                  bottom: TabBar(
                    controller: page.tabs,
                    // 눌러도 배경색이 바뀌지 않고, 밑줄은 탭 칸 너비만큼.
                    overlayColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                    splashFactory: NoSplash.splashFactory,
                    indicatorSize: TabBarIndicatorSize.tab,
                    tabs: const [
                      Tab(text: "QT"),

                      Tab(text: "PBS"),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: page.tabs,
              children: [
                page.qts.isEmpty
                    ? const DevotionEmpty(
                        label: "QT",
                        icon: LucideIcons.bookOpen,
                      )
                    : Builder(
                        builder: (context) => CustomScrollView(
                          slivers: [
                            SliverOverlapInjector(
                              handle:
                                  NestedScrollView.sliverOverlapAbsorberHandleFor(
                                    context,
                                  ),
                            ),

                            SliverPadding(
                              // 마지막 카드가 + 버튼에 가리지 않게 아래를 띄운다.
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.lg,
                                AppSpacing.lg,
                                AppSpacing.lg,
                                AppSpacing.lg + 56 + AppSpacing.lg,
                              ),
                              sliver: SliverList.separated(
                                itemCount: page.qts.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.md),
                                itemBuilder: (_, i) => DevotionCard(
                                  passage: page.qts[i].passage,
                                  date: page.qts[i].date,
                                  preview: page.qts[i].meditation,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                // shortcut: PBS 저장소가 아직 없어 빈 화면만 보인다, 저장을 만들면 VM으로 목록을 불러온다
                const DevotionEmpty(
                  label: "PBS",
                  icon: LucideIcons.bookOpenText,
                ),
              ],
            ),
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
