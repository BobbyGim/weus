import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 탭 바 한 칸: 아이콘 위, 라벨 아래. [selected]면 칸 전체에 회색 알약을 깔고
/// 아이콘·라벨을 진하게 한다 (Lucide엔 채운 아이콘이 없어 면과 굵기로 구분).
class AppTabBarItem extends StatelessWidget {
  const AppTabBarItem({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;

  final String label;

  final bool selected;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final color = selected ? scheme.onSurface : scheme.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            // 투명은 같은 회색의 알파 0으로: Colors.transparent(투명한 검정)로 바뀌면
            // 중간 색이 어두워져 탭을 누를 때 알약이 깜빡여 보인다.
            color: selected
                ? scheme.surfaceContainer
                : scheme.surfaceContainer.withAlpha(0),
            borderRadius: BorderRadius.circular(AppRadius.full),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: color),

              const SizedBox(height: 2),

              Text(
                label,
                maxLines: 1,
                style: text.labelSmall!.copyWith(
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
