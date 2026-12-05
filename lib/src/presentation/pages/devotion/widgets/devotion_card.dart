import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/utils/utils.dart";

/// QT·PBS 목록 한 장: 본문(성경 구절)과 날짜, 아래에 묵상 두 줄 미리보기.
class DevotionCard extends StatelessWidget {
  const DevotionCard({
    super.key,
    required this.passage,
    required this.date,
    required this.preview,
  });

  final String passage;

  final DateTime date;

  final String preview;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    passage,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium,
                  ),
                ),

                const SizedBox(width: AppSpacing.sm),

                Text(
                  formatMonthDayWeekday(date),
                  style: text.labelMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),

            const SizedBox(height: AppSpacing.sm),

            Text(
              preview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
