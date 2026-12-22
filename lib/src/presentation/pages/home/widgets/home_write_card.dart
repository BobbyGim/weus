import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 홈의 쓰기 바로가기 한 칸: 아이콘, 이름, 한 줄 설명을 가운데 정렬. 카드 전체를 누를 수 있다.
class HomeWriteCard extends StatelessWidget {
  const HomeWriteCard({
    super.key,
    required this.icon,
    required this.label,
    required this.caption,
    required this.onTap,
  });

  final IconData icon;

  final String label;

  final String caption;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Material(
      color: scheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: scheme.primary),

              const SizedBox(height: AppSpacing.md),

              Text(
                label,
                textAlign: TextAlign.center,
                style: text.titleSmall!.copyWith(fontWeight: FontWeight.w700),
              ),

              const SizedBox(height: 2),

              Text(
                caption,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall!.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
