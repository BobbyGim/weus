import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../tab_scroll_reset.dart";

/// [animate]: 등장 애니메이션 여부 (OS의 동작 줄이기 설정이면 false).
/// [replayKey]: 하단 탭으로 다른 탭에서 [path] 탭으로 넘어올 때마다 바뀌어 애니메이션을 다시 재생한다.
({bool animate, Key replayKey}) useAppEntrance(WidgetRef ref, String path) {
  final context = useContext();

  final replay = useState(0);

  ref.listen(tabSelectionProvider, (prev, next) {
    // 같은 탭 재탭은 제외. 앱 시작 후 첫 탭 선택(prev.path == "")은 이전 탭을 몰라서 제외
    // shortcut: push 화면에서 돌아오거나 context.go로 탭을 옮길 땐 재생 안 함
    final from = prev?.path ?? "";

    if (next.path == path && from.isNotEmpty && from != path) replay.value++;
  });

  return (
    animate: !MediaQuery.disableAnimationsOf(context),
    replayKey: ValueKey(replay.value),
  );
}
