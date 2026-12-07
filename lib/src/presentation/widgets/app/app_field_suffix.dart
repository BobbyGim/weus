import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

/// 입력칸 오른쪽 버튼. 입력이 있으면 한 번에 지우기, [onToggleObscure]를 주면
/// 비밀번호 보기·숨기기도 붙는다. 입력할 때마다 부모가 다시 그려야 지우기 버튼이 따라간다.
class AppFieldSuffix extends StatelessWidget {
  const AppFieldSuffix({
    super.key,
    required this.controller,
    this.obscure = true,
    this.onToggleObscure,
  });

  final TextEditingController controller;

  final bool obscure;

  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (controller.text.isNotEmpty)
          IconButton(
            tooltip: "지우기",
            onPressed: controller.clear,
            icon: const Icon(
              LucideIcons.circleX,
              size: 20,
              color: AppColors.gray600,
            ),
          ),

        if (onToggleObscure != null)
          IconButton(
            tooltip: obscure ? "비밀번호 보기" : "비밀번호 숨기기",
            onPressed: onToggleObscure,
            icon: Icon(
              obscure ? LucideIcons.eye : LucideIcons.eyeOff,
              size: 20,
              color: AppColors.gray600,
            ),
          ),
      ],
    );
  }
}
