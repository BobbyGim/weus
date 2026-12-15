import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";

import "hooks/hooks.dart";

/// 화면의 섹션이 처음 그려질 때 제자리에서 서서히 나타나게 한다(페이드). [index] 순서대로
/// 80ms씩 늦게 시작해 위에서부터 하나씩 뜬다. 탭을 오갈 때는 다시 재생하지 않는다
/// (누를 때마다 화면이 깜빡여 보여서).
class AppEntrance extends HookWidget {
  const AppEntrance({super.key, this.index = 0, required this.child});

  final int index;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final animate = useAppEntrance();

    // 목록에서 화면 밖으로 나갔다 돌아와도 다시 재생되지 않게 살려 둔다
    useAutomaticKeepAlive();

    if (!animate) return child;

    return child
        .animate(delay: (80 * index).ms)
        .fadeIn(duration: 360.ms, curve: Curves.easeOutCubic);
  }
}
