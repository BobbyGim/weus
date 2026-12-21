import "package:cupertino_ui/cupertino_ui.dart";

/// 되돌리기 어려운 동작을 아래에서 올라오는 액션시트로 묻는다 (일정 삭제, 모임 나가기,
/// 신청 취소 …). [action]을 누르면 true, 취소([cancel])하거나 바깥을 누르면 false.
/// [action]은 빨간색이고, 만들기처럼 파괴적이지 않은 확인은 [destructive]를 false로.
/// [dismissible]이 false면 바깥을 눌러도 닫히지 않아 둘 중 하나를 꼭 고르게 한다.
/// [actionColor]·[cancelColor]를 주면 [action]·[cancel] 글자를 그 색으로 (예: 이어 쓰기 파랑, 취소 빨강).
Future<bool> showAppConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String action,
  String cancel = "닫기",
  bool destructive = true,
  Color? actionColor,
  Color? cancelColor,
  bool dismissible = true,
}) async =>
    await showCupertinoModalPopup<bool>(
      context: context,
      barrierDismissible: dismissible,
      builder: (context) => CupertinoActionSheet(
        title: Text(title),
        message: Text(message),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: destructive,
            isDefaultAction: !destructive,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              action,
              style: actionColor == null
                  ? null
                  : TextStyle(
                      color: CupertinoDynamicColor.resolve(
                        actionColor,
                        context,
                      ),
                    ),
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(
            cancel,
            style: cancelColor == null
                ? null
                : TextStyle(
                    color: CupertinoDynamicColor.resolve(cancelColor, context),
                  ),
          ),
        ),
      ),
    ) ??
    false;
