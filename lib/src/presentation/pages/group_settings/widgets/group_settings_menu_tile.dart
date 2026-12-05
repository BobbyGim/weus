import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 그룹 설정 메뉴의 한 줄: 아이콘, 이름, 오른쪽에 지금 값([value])과 ›.
/// [highlight]면 값을 강조한다 (처리할 가입 신청이 있을 때).
class GroupSettingsMenuTile extends StatelessWidget {
  const GroupSettingsMenuTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;

  final String label;

  final String value;

  final VoidCallback onTap;

  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    return ListTile(
      contentPadding: const EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.md,
      ),
      leading: Icon(icon, size: 20, color: scheme.onSurface),
      title: Text(label, style: text.bodyLarge),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: text.bodyMedium!.copyWith(
              color: highlight ? scheme.primary : scheme.onSurfaceVariant,
              fontWeight: highlight ? FontWeight.w600 : null,
            ),
          ),

          const SizedBox(width: AppSpacing.xs),

          const Icon(
            LucideIcons.chevronRight,
            size: 20,
            color: AppColors.gray400,
          ),
        ],
      ),
      onTap: onTap,
    );
  }
}
