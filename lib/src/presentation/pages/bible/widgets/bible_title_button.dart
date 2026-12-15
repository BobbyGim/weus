import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 성경 탭 위에 붙어 남는 "창세기 1장 ▾". 누르면 책·장·절 고르기 시트가 열린다.
class BibleTitleButton extends StatelessWidget {
  const BibleTitleButton({super.key, required this.title, required this.onTap});

  final String title;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      hint: "다른 책·장 고르기",
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),

              const SizedBox(width: AppSpacing.xs),

              const Icon(LucideIcons.chevronDown, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
