import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";
import "devotion_card.dart";
import "devotion_empty.dart";

/// 한 탭(QT·PBS)의 목록: 불러오는 중·실패·빈 화면, 끝에 닿으면 [onScroll]이 다음 페이지를 부른다.
/// NestedScrollView의 탭 안에 놓여, 위에 붙은 탭 줄만큼 목록을 내린다.
class DevotionListView extends StatelessWidget {
  const DevotionListView({
    super.key,
    required this.data,
    required this.label,
    required this.icon,
    required this.onScroll,
    required this.onRetry,
    required this.onLoadMore,
    required this.onOpen,
  });

  final AsyncValue<DevotionList> data;

  /// "QT" 또는 "PBS" (빈 화면·실패 안내에 쓴다).
  final String label;

  final IconData icon;

  final bool Function(ScrollNotification notification) onScroll;

  /// 첫 페이지를 다시 불러온다.
  final VoidCallback onRetry;

  /// 다음 페이지를 다시 불러온다.
  final VoidCallback onLoadMore;

  /// 글 id로 상세를 연다.
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final list = data.value;

    if (list == null) {
      return Center(
        child: data.hasError
            ? AppRetry(message: "$label를 불러오지 못했어요", onRetry: onRetry)
            : const CircularProgressIndicator(),
      );
    }

    if (list.items.isEmpty) return DevotionEmpty(label: label, icon: icon);

    return NotificationListener<ScrollNotification>(
      onNotification: onScroll,
      child: CustomScrollView(
        slivers: [
          SliverOverlapInjector(
            handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              0,
            ),
            sliver: SliverList.separated(
              itemCount: list.items.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, i) {
                final d = list.items[i];

                return DevotionCard(
                  passage: d.passage,
                  date: d.createdAt.toLocal(),
                  draft: !d.completed,
                  // 쓴 칸 중 쓰는 순서로 첫 칸을 미리 보여 준다.
                  preview:
                      d.type.sections
                          .map((s) => d.sections[s.key])
                          .nonNulls
                          .firstOrNull ??
                      "",
                  onTap: () => onOpen(d.id),
                );
              },
            ),
          ),

          if (list.hasMore)
            SliverToBoxAdapter(
              child: AppLoadMore(failed: list.failed, onRetry: onLoadMore),
            ),

          // 마지막 카드가 + 버튼과 탭 캡슐(뒤가 비치는 하단 탭)에 가리지 않게 아래를 띄운다.
          SliverPadding(
            padding: EdgeInsets.only(
              bottom:
                  AppSpacing.lg +
                  56 +
                  AppSpacing.lg +
                  MediaQuery.paddingOf(context).bottom,
            ),
          ),
        ],
      ),
    );
  }
}
