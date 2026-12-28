import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

/// 승인 대기 중인 내 신청과 내가 속한 모임 (둘 다 없으면 안내).
/// 내 모임은 20개씩, 끝에 가까워지면 다음 20개. + 버튼으로 모임 만들기,
/// "내 그룹" 옆 아이콘(돋보기·티켓)으로 그룹 찾기·코드로 참여.
class GroupPage extends HookConsumerWidget {
  const GroupPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = useGroupPage(ref);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    // 빈 화면·실패 안내·로딩을 헤더 아래 남는 곳 가운데에 (키보드·작은 화면이면 스크롤).
    Widget fill(Widget child) => CustomScrollView(
      slivers: [
        const SliverToBoxAdapter(child: AppHeader()),

        SliverFillRemaining(hasScrollBody: false, child: child),
      ],
    );

    Widget heading(String label, {Widget? trailing}) => Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: text.titleSmall!.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),

          ?trailing,
        ],
      ),
    );

    Widget card(Group group) => GroupCard(
      name: group.name,
      description: group.description,
      memberCount: group.memberCount,
      onTap: () => page.openGroup(group.id),
      // 대기 중인 가입 신청 수 (모임장에게만 오고, 아니면 0이라 숨는다).
      count: group.pendingRequestCount,
    );

    final body = switch (page.data.value) {
      (
        mine: (groups: [], hasMore: _, loadingMore: _, failed: _),
        requests: [],
      ) =>
        fill(const AppEntrance(child: GroupEmpty())),

      (
        mine: (:final groups, :final hasMore, loadingMore: _, :final failed),
        :final requests,
      ) =>
        NotificationListener<ScrollNotification>(
          onNotification: page.onScroll,
          child: ListView(
            // 마지막 카드가 + 버튼과 탭 캡슐(뒤가 비치는 하단 탭)에 가리지 않게 아래를 띄운다.
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg +
                  56 +
                  AppSpacing.lg +
                  MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              const AppHeader(inset: false),

              const SizedBox(height: AppSpacing.sm),

              if (requests.isNotEmpty)
                AppEntrance(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: AppSpacing.sm),

                      heading("승인 대기 중"),

                      const SizedBox(height: AppSpacing.sm),

                      for (final request in requests) ...[
                        GroupRequestCard(
                          request: request,
                          onCancel: () => page.cancel(request),
                        ),

                        const SizedBox(height: AppSpacing.md),
                      ],

                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),

              AppEntrance(
                index: requests.isNotEmpty ? 1 : 0,
                child: heading(
                  "내 그룹",
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton.icon(
                        onPressed: page.openExplore,
                        icon: const Icon(LucideIcons.search, size: 20),
                        label: const Text("그룹 찾기"),
                      ),

                      // 티켓 아이콘만으로는 "초대 코드"가 떠오르지 않아 글자를 붙인다.
                      TextButton.icon(
                        onPressed: page.openJoin,
                        icon: const Icon(LucideIcons.ticket, size: 20),
                        label: const Text("코드 참여"),
                      ),
                    ],
                  ),
                ),
              ),

              if (groups.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                  child: Text(
                    "아직 참여한 그룹이 없어요",
                    textAlign: TextAlign.center,
                    style: text.bodyMedium!.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),

              // 첫 화면에 보이는 카드(앞 6개)만 하나씩 등장. 더 불러온 카드는 그냥 붙는다.
              for (final (i, group) in groups.indexed) ...[
                i < 6
                    ? AppEntrance(
                        index: (requests.isNotEmpty ? 2 : 1) + i,
                        child: card(group),
                      )
                    : card(group),

                const SizedBox(height: AppSpacing.md),
              ],

              // 더 있으면 끝에 로딩(실패하면 다시 시도) 한 칸.
              if (hasMore) AppLoadMore(failed: failed, onRetry: page.loadMore),
            ],
          ),
        ),

      null when page.data.hasError => fill(
        Center(
          child: AppRetry(message: "그룹을 불러오지 못했어요", onRetry: page.refresh),
        ),
      ),

      null => fill(const Center(child: CircularProgressIndicator())),
    };

    return TabScrollReset(
      path: "/group",
      child: AppLoadingOverlay(
        loading: page.busy,
        label: "신청 취소 중",
        child: Stack(
          children: [
            Positioned.fill(child: body),

            Positioned(
              right: AppSpacing.lg,
              // 탭 캡슐(뒤가 비치는 하단 탭) 위에 뜨게 한다.
              bottom: AppSpacing.lg + MediaQuery.paddingOf(context).bottom,
              child: AppEntrance(
                index: 1,
                child: AppFab(
                  icon: LucideIcons.plus,
                  tooltip: "그룹 만들기",
                  onPressed: page.openCreate,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
