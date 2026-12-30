import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";

import "app_confirm_sheet.dart";
import "app_leave_swipe.dart";

/// 쓰던 내용이 있으면([dirty]) 나가기 전에 묻는다: 뒤로가기 버튼([AppBackButton]),
/// 안드로이드 뒤로, 시트 바깥 누르기. [dirty]인 동안은 iOS 스와이프 뒤로가 꺼진다.
/// 확인 없이 닫히는 바텀시트 끌어 닫기는 막지 못하므로, 시트는 `enableDrag: false`로 연다.
/// 나가도 내용이 남는 화면(자동 저장)은 [title]·[message]를 따로 준다.
/// [swipe]면 꺼진 iOS 스와이프 뒤로 대신, 왼쪽 가장자리를 밀어도 묻는다 ([AppLeaveSwipe]).
class AppLeaveGuard extends StatelessWidget {
  const AppLeaveGuard({
    super.key,
    required this.dirty,
    this.title = "작성을 그만둘까요?",
    this.message = "지금 나가면 쓰던 내용이 사라져요.",
    this.cancel = "계속 쓰기",
    this.swipe = false,
    required this.child,
  });

  final bool dirty;

  final String title;

  final String message;

  final String cancel;

  final bool swipe;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;

        final ok = await showAppConfirmSheet(
          context,
          title: title,
          message: message,
          action: "나가기",
          cancel: cancel,
        );

        if (!ok || !context.mounted) return;

        // 딥링크로 바로 열어 돌아갈 화면이 없으면 홈으로.
        context.canPop() ? Navigator.of(context).pop() : context.go("/");
      },
      child: Stack(
        // 시트 안에서도 child의 크기가 달라지지 않게 받은 제약을 그대로 넘긴다.
        fit: StackFit.passthrough,
        children: [
          child,

          if (swipe &&
              dirty &&
              Theme.of(context).platform == TargetPlatform.iOS)
            const AppLeaveSwipe(),
        ],
      ),
    );
  }
}
