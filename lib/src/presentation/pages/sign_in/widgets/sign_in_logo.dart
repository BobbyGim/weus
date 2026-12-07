import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/theme/theme.dart";

import "hooks/hooks.dart";

/// 스플래시처럼 로고 마크 아래에 워드마크 "WeUs".
/// dev·staging은 7번 누르면 테스트 계정이 [email]·[password]에 채워진다.
class SignInLogo extends HookWidget {
  const SignInLogo({super.key, required this.email, required this.password});

  final TextEditingController email;

  final TextEditingController password;

  @override
  Widget build(BuildContext context) {
    final onTap = useSignInLogo(email: email, password: password);

    final text = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            "assets/image/logo_mark.png",
            height: 88,
            excludeFromSemantics: true,
          ),

          const SizedBox(height: AppSpacing.lg),

          Text(
            "WeUs",
            style: text.displaySmall!.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
