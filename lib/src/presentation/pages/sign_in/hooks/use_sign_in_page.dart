import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

import "../view_models/view_models.dart";

/// 로그인 폼. 이메일과 비밀번호가 다 있고 로그인 중이 아니면 [canSubmit].
/// 로그인이 실패하면 스낵바로 알린다. [openSignUp]은 회원가입으로.
({
  TextEditingController email,
  TextEditingController password,
  bool obscure,
  VoidCallback toggleObscure,
  bool loading,
  bool canSubmit,
  VoidCallback submit,
  VoidCallback? social,
  VoidCallback openSignUp,
})
useSignInPage(WidgetRef ref) {
  final context = useContext();

  final loading = ref.watch(signInViewModelProvider).isLoading;

  ref.listen(signInViewModelProvider, (_, next) {
    if (next case AsyncError(:final error)) {
      showAppSnackBar(
        context,
        error is AuthFailure ? error.message : "잠시 후 다시 시도해 주세요",
      );
    }
  });

  final email = useTextEditingController();

  final password = useTextEditingController();

  final obscure = useState(true);

  // 입력할 때마다 다시 그려서 버튼이 입력을 따라간다.
  useListenable(Listenable.merge([email, password]));

  final filled = email.text.trim().isNotEmpty && password.text.isNotEmpty;

  return (
    email: email,
    password: password,
    obscure: obscure.value,
    toggleObscure: () => obscure.value = !obscure.value,
    loading: loading,
    canSubmit: filled && !loading,
    submit: () => ref
        .read(signInViewModelProvider.notifier)
        .signIn(email: email.text.trim(), password: password.text),
    // shortcut: 카카오·애플 로그인은 연결 전이라 버튼을 숨긴다(null). 연결하면 각 ViewModel 호출로.
    // 로그인 버튼만큼 눈에 띄는데 눌러도 "준비 중"뿐인 버튼은 고를 것만 늘린다.
    social: null,
    openSignUp: () => context.go("/signin/signup"),
  );
}
