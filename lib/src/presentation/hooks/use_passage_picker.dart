import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// QT·PBS 본문([passage]) 정하기. [pick]은 본문 고르기 시트를 띄워 고른 본문("요한복음 3:16-18")으로 정하고
/// (고르지 않고 닫으면 그대로), [change]는 주어진 본문으로 정한다.
/// 이미 정한 본문을 다른 본문으로 바꾸는 것이면 정말 바꿀지 한 번 묻는다([message]는 무엇이 지워지는지).
/// 바꿨으면 true, 처음 정했거나 그대로면 false: true일 때 쓰던 칸을 비우는 건 부르는 쪽이 한다.
({Future<bool> Function() pick, Future<bool> Function(String next) change})
usePassagePicker(TextEditingController passage, {required String message}) {
  final context = useContext();

  Future<bool> change(String next) async {
    final before = passage.text.trim();

    if (next == before) return false;

    if (before.isEmpty) {
      passage.text = next;

      return false;
    }

    final confirmed = await showAppConfirmSheet(
      context,
      title: "본문을 변경할까요?",
      message: "$before → $next\n$message",
      action: "변경",
    );

    if (!confirmed || !context.mounted) return false;

    passage.text = next;

    return true;
  }

  Future<bool> pick() async {
    // 키보드가 떠 있으면 내린다.
    FocusScope.of(context).unfocus();

    final picked = await showBiblePassageSheet(context);

    if (picked == null || !context.mounted) return false;

    return change(picked);
  }

  return (pick: pick, change: change);
}
