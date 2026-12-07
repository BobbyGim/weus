import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "../app/app.dart";

/// 모임 카테고리 칩 (최대 3개). 3개를 고르면 나머지 칩은 눌리지 않는다.
/// [categories]가 비어 있으면 불러오는 중이고, [onRetry]가 있으면 불러오지 못한 것이다.
class GroupCategoryChips extends StatelessWidget {
  const GroupCategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onToggle,
    this.onRetry,
  });

  /// 고를 수 있는 카테고리 전부.
  final List<GroupCategory> categories;

  /// 고른 카테고리 id.
  final List<String> selected;

  final ValueChanged<String> onToggle;

  /// 카테고리를 불러오지 못했을 때 다시 불러온다.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    // 비어 있으면 고를 칩이 없어 다음으로 갈 수 없으니, 무엇을 기다리는지 보여 준다.
    if (categories.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Center(
          child: onRetry == null
              ? const CircularProgressIndicator(semanticsLabel: "카테고리 불러오는 중")
              : AppRetry(message: "카테고리를 불러오지 못했어요", onRetry: onRetry),
        ),
      );
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final c in categories)
          FilterChip(
            label: Text(c.name),
            selected: selected.contains(c.id),
            showCheckmark: false,
            onSelected: selected.length < 3 || selected.contains(c.id)
                ? (_) => onToggle(c.id)
                : null,
          ),
      ],
    );
  }
}
