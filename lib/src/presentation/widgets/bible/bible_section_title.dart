import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 절 위에 붙는 단락 소제목. [level] 1은 큰 단락(굵게, 위를 넓게 띄움), 2는 그 안의
/// 작은 단락(작고 흐리게). [first]면 장 맨 위(1절 위)라 위 여백 없이 붙인다.
class BibleSectionTitle extends StatelessWidget {
  const BibleSectionTitle({
    super.key,
    required this.level,
    required this.title,
    this.first = false,
  });

  final int level;

  final String title;

  final bool first;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final major = level <= 1;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.sm,
        first
            ? 0
            : major
            ? AppSpacing.xxxl
            : AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.sm,
      ),
      child: Semantics(
        header: true,
        child: Text(
          title,
          // 큰 단락은 본문(17)과 같은 크기로 굵게만 해 헤더보다 튀지 않게 한다.
          style: major
              ? text.headlineSmall!.copyWith(fontSize: 17)
              : text.titleSmall!.copyWith(color: scheme.onSurfaceVariant),
        ),
      ),
    );
  }
}
