import "package:material_ui/material_ui.dart";

import "app_confirm_sheet.dart";

/// 쓰던 내용이 있으면([dirty]) 나가기 전에 묻는다: 뒤로가기 버튼([AppBackButton]),
/// 안드로이드 뒤로, 시트 바깥 누르기. [dirty]인 동안은 iOS 스와이프 뒤로가 꺼진다.
/// 확인 없이 닫히는 바텀시트 끌어 닫기는 막지 못하므로, 시트는 `enableDrag: false`로 연다.
class AppLeaveGuard extends StatelessWidget {
  const AppLeaveGuard({super.key, required this.dirty, required this.child});

  final bool dirty;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;

        final ok = await showAppConfirmSheet(
          context,
          title: "작성을 그만둘까요?",
          message: "지금 나가면 쓰던 내용이 사라져요.",
          action: "나가기",
          cancel: "계속 쓰기",
        );

        if (ok && context.mounted) Navigator.of(context).pop();
      },
      child: child,
    );
  }
}
