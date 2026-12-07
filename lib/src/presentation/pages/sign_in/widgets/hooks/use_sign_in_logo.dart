import "package:cupertino_ui/cupertino_ui.dart"
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        showCupertinoModalPopup;
import "package:flutter/services.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";

/// 로고 탭. dev·staging에서는 7번 연속(2초 이내 간격) 누르면 테스트 계정 목록이 떠서,
/// 고른 계정의 이메일·비밀번호를 [email]·[password]에 채운다. prod에서는 아무 일도 없다.
VoidCallback useSignInLogo({
  required TextEditingController email,
  required TextEditingController password,
}) {
  final context = useContext();

  final taps = useRef(0);

  final lastTap = useRef(DateTime(0));

  void onLogoTap() {
    // appFlavor는 const라 prod 빌드에서는 이 아래 코드(계정 문자열 포함)가 빠진다.
    if (appFlavor == "prod") return;

    final now = DateTime.now();

    final streak = now.difference(lastTap.value) < const Duration(seconds: 2);

    taps.value = streak ? taps.value + 1 : 1;

    lastTap.value = now;

    if (taps.value < 7) return;

    taps.value = 0;

    showCupertinoModalPopup<void>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text("테스트 계정"),
        actions: [
          for (final account in _testAccounts)
            CupertinoActionSheetAction(
              onPressed: () {
                email.text = account.email;

                password.text = account.password;

                Navigator.of(context).pop();
              },
              child: Text("${account.label} (${account.email})"),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("닫기"),
        ),
      ),
    );
  }

  return onLogoTap;
}

/// dev·staging 테스트 계정 (prod 빌드에서는 위 appFlavor 검사로 코드가 빠진다).
/// 그룹 가입 신청·수락은 두 계정을 바꿔 가며 확인한다.
const _testAccounts = [
  (label: "김정현", email: "tester@naver.com", password: "124312"),
  (label: "테스트 그룹장", email: "tester@weus.test", password: "weus1234!"),
];
