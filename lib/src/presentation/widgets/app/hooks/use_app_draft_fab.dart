import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";

/// 저장하는 동안([saving]) 계속 도는 회전값. 저장이 끝나면 돌던 바퀴를 마저 돌고 멈춰서,
/// 금방 끝난 저장도 한 바퀴는 보인다. 동작 줄이기를 켠 사람에게는 돌지 않는다.
Animation<double> useAppDraftFab(bool saving) {
  final context = useContext();

  final spin = useAnimationController(
    duration: const Duration(milliseconds: 700),
  );

  useEffect(() {
    if (MediaQuery.disableAnimationsOf(context)) return null;

    if (saving) {
      spin.repeat();
    } else if (spin.isAnimating) {
      spin.forward().whenComplete(() => spin.value = 0);
    }

    return null;
  }, [saving]);

  return spin;
}
