import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// QT·PBS 탭. 위 탭으로 둘 중 하나를 고르고, 기본은 QT.
class DevotionPage extends HookConsumerWidget {
  const DevotionPage({super.key, this.pbs = false});

  /// true면 PBS 탭을 보여 준다 (`/devotion?tab=pbs`).
  final bool pbs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useDevotionPage(ref, pbs: pbs);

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
                DevotionListView(
                  data: page.qt.data,
                  label: "QT",
                  icon: LucideIcons.bookOpen,
                  onScroll: page.qt.onScroll,
                  onRetry: page.qt.refresh,
                  onLoadMore: page.qt.loadMore,
                  onOpen: page.qt.open,
                ),

                DevotionListView(
                  data: page.pbs.data,
                  label: "PBS",
                  icon: LucideIcons.bookOpenText,
                  onScroll: page.pbs.onScroll,
                  onRetry: page.pbs.refresh,
                  onLoadMore: page.pbs.loadMore,
                  onOpen: page.pbs.open,
                ),
              ],
            ),
          ),
        ),

        Positioned(
          right: AppSpacing.lg,
          // 탭 캡슐(뒤가 비치는 하단 탭) 위에 뜨게 한다.
          bottom: AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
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
