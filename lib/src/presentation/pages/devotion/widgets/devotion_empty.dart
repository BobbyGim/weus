import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 한 탭(QT 또는 PBS)에 쓴 글이 없을 때.
class DevotionEmpty extends StatelessWidget {
  const DevotionEmpty({super.key, required this.label, required this.icon});

  final String label;

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 36,
            backgroundColor: scheme.primaryContainer,
            foregroundColor: scheme.onPrimaryContainer,
            child: Icon(icon, size: 32),
          ),

          const SizedBox(height: AppSpacing.lg),

          Text("아직 쓴 $label가 없어요", style: text.titleMedium),

          const SizedBox(height: AppSpacing.sm),

          Text(
            "+ 버튼으로 첫 $label를 적어 보세요",
            textAlign: TextAlign.center,
            style: text.bodyMedium!.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
