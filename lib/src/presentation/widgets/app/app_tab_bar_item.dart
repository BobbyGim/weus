import "package:material_ui/material_ui.dart";

/// 탭 바 한 칸: 아이콘 위, 라벨 아래. [selected]면 아이콘·라벨을 진하게 한다
/// (Lucide엔 채운 아이콘이 없어 굵기로 구분). 회색 알약은 [AppTabBar]가 칸 아래에 깐다.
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
        child: SizedBox.expand(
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
