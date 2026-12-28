import "dart:async";

import "package:cupertino_ui/cupertino_ui.dart" show CupertinoColors;
import "package:flutter/foundation.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// QT·PBS 자동 저장: 화면을 열 때 [read]로 저장 버튼을 누르지 않고 나간 글이 있는지 보고,
/// 있으면 이어 쓸지 묻는다. 이어 쓰면 [resume] 하고 [inputs]에 채우고, 새로 쓰면 [discard] 한다
/// ([label]은 "QT"·"PBS"). 저장 버튼을 누른 글은 남아 있지 않아 늘 새로 쓴다.
/// 그 뒤로는 10초마다 바뀐 게 있으면 [write]로 저장한다 (화면을 닫을 때도 한 번).
/// [inputs]는 칸 이름 → 입력 컨트롤러, [write]는 빈 칸을 뺀 칸 이름 → 글을 받아
/// 서버에 저장했으면 true를 준다 (false면 다음 10초에 다시 보낸다).
/// [saving]은 서버에 보내는 중인지.
/// [fields]는 지금 쓴 내용, [saveNow]는 10초를 기다리지 않고 바로 저장한다 (못 하면 이유를 알린다).
/// [stop]은 저장 버튼으로 저장한 뒤 불러서, 그 뒤로는 자동 저장을 멈춘다.
/// [confirm]이 false면 묻지 않고 바로 채운다 (이미 있는 글을 고칠 때: [read]가 그 글을 준다).
/// [onReady]는 쓰던 글 확인(묻기·채우기)이 다 끝난 뒤 한 번 부른다.
({
  bool saving,
  Map<String, String> Function() fields,
  VoidCallback saveNow,
  VoidCallback stop,
})
useDevotionDraft({
  required String label,
  required Map<String, TextEditingController> inputs,
  required Future<Map<String, String>?> Function() read,
  required VoidCallback resume,
  required Future<void> Function() discard,
  required Future<bool> Function(Map<String, String> fields) write,
  bool confirm = true,
  VoidCallback? onReady,
}) {
  final context = useContext();

  final stopped = useRef(false);

  // 보내는 중인 요청 수. 0보다 크면 저장 중이다.
  final sending = useState(0);

  // 마지막으로 보낸(또는 불러온) 내용. 같으면 다시 보내지 않는다.
  final last = useRef<Map<String, String>>(const {});

  Map<String, String> snapshot() => {
    for (final e in inputs.entries)
      if (e.value.text.trim().isNotEmpty) e.key: e.value.text,
  };

  // [closing]이면 화면이 닫히는 중이라 표시는 바꾸지 않는다. [manual]이면 버튼으로 누른 것이라
  // 저장하지 못했을 때 이유를 알린다.
  void flush({bool closing = false, bool manual = false}) {
    if (stopped.value) return;

    final now = snapshot();

    if (!manual && mapEquals(now, last.value)) return;

    // 본문이 없으면 서버에 보낼 수 없다 (기기에는 남긴다).
    if (manual && !now.containsKey("passage")) {
      showAppSnackBar(context, "본문을 적으면 저장돼요");

      return;
    }

    final before = last.value;

    last.value = now;

    if (!closing) sending.value++;

    write(now).then((saved) {
      if (closing || !context.mounted) return;

      sending.value--;

      if (saved) return;

      // 못 보냈으면 다음 10초에 다시 보낸다 (그사이 더 쓴 게 없을 때만 되돌린다).
      if (identical(last.value, now)) last.value = before;

      if (manual) {
        showAppSnackBar(context, "저장하지 못했어요. 잠시 후 다시 시도해 주세요");
      }
    });
  }

  // 쓰던 글이 있으면 이어 쓸지 묻고 채운다.
  Future<void> restore() async {
    final draft = await read();

    // 불러오는 사이에 이미 쓰기 시작했으면 묻지 않는다.
    if (draft == null || !context.mounted || snapshot().isNotEmpty) return;

    // 저장을 누르지 않고 나간 글만 남아 있다. 그대로 채우지 않고 이어 쓸지 묻는다.
    final resumed =
        !confirm ||
        await showAppConfirmSheet(
          context,
          title: "저장하지 않은 $label가 있어요",
          message: "마지막으로 쓰던 글을 이어서 쓸까요?",
          action: "이어 쓰기",
          cancel: "취소",
          destructive: false,
          actionColor: CupertinoColors.systemBlue,
          cancelColor: CupertinoColors.systemRed,
          dismissible: false,
        );

    if (!context.mounted) return;

    if (!resumed) {
      await discard();

      return;
    }

    resume();

    for (final e in draft.entries) {
      inputs[e.key]?.text = e.value;
    }

    last.value = draft;
  }

  useEffect(() {
    restore().whenComplete(() {
      if (context.mounted) onReady?.call();
    });

    final timer = Timer.periodic(const Duration(seconds: 10), (_) => flush());

    return () {
      timer.cancel();

      flush(closing: true);
    };
  }, const []);

  // 앱이 가려지면(곧 꺼질 수 있음) 10초를 기다리지 않고 바로 보낸다. 기도 타이머는 그보다 앞선 inactive에서
  // 기도 시간을 넣어 두니, 여기서 그 시간까지 함께 보낸다.
  useOnAppLifecycleStateChange((_, state) {
    if (state == AppLifecycleState.hidden) flush();
  });

  return (
    saving: sending.value > 0,
    fields: snapshot,
    // 눌렀는데 바뀐 게 없어도 다시 보내서, 저장되는 동안 아이콘이 돌고 시각이 새로 된다.
    saveNow: () => flush(manual: true),
    stop: () => stopped.value = true,
  );
}
