import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 책 이름 한 칸. 누르면 그 책의 장을 고른다. [selected]면 지금 보고 있는 책.
/// 구약·신약 버튼도 같은 모양이다 ([square]면 모서리를 각지게, 글씨는 굵게 700).
class BibleBookTile extends StatelessWidget {
  const BibleBookTile({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
    this.square = false,
  });

  final String name;

  final bool selected;

  final VoidCallback onTap;

  final bool square;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      color: selected ? scheme.primary : scheme.surfaceContainer,
      borderRadius: square ? null : BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
            child: Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: selected ? scheme.onPrimary : null,
                fontWeight: square ? FontWeight.w700 : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
