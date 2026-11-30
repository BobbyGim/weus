import "package:flutter_animate/flutter_animate.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "hooks/hooks.dart";

/// 탭 화면의 섹션이 살짝 올라오며 나타나게 한다. [index] 순서대로 80ms씩 늦게 시작해
/// 위에서부터 하나씩 뜬다. 하단 탭으로 [path] 탭에 다시 들어오면 처음부터 재생한다.
/// 다시 재생할 때 [child]는 새로 만들어져 안의 상태(캐러셀 위치 등)가 초기화된다.
class AppEntrance extends HookConsumerWidget {
  const AppEntrance({
    super.key,
    required this.path,
    this.index = 0,
    required this.child,
  });

  final String path;

  final int index;

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:animate, :replayKey) = useAppEntrance(ref, path);

    // 목록에서 화면 밖으로 나갔다 돌아와도 다시 재생되지 않게 살려 둔다
    useAutomaticKeepAlive();

    if (!animate) return child;

    return child
        .animate(key: replayKey, delay: (80 * index).ms)
        .fadeIn(duration: 360.ms, curve: Curves.easeOutCubic)
        .moveY(begin: 16, end: 0, duration: 360.ms, curve: Curves.easeOutCubic);
  }
}
