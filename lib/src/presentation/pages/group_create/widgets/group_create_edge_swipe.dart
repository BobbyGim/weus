import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";

import "hooks/hooks.dart";

/// iOS 뒤로가기 끌기처럼 왼쪽 가장자리에서 시작한 끌기만 받는 투명한 띠.
/// Stack 안에서 단계 내용 위에 놓는다. 탭은 아래 위젯으로 그대로 간다.
/// iOS가 아니면 아무것도 그리지 않는다 (안드로이드는 시스템 뒤로가기).
class GroupCreateEdgeSwipe extends HookWidget {
  const GroupCreateEdgeSwipe({
    super.key,
    required this.pages,
    required this.step,
    required this.onBack,
    required this.onClose,
  });

  final PageController pages;

  final int step;

  final VoidCallback onBack;

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final swipe = useGroupCreateEdgeSwipe(
      pages: pages,
      step: step,
      onBack: onBack,
      onClose: onClose,
    );

    if (swipe == null) return const SizedBox.shrink();

    return Positioned(
      left: 0,
      top: 0,
      bottom: 0,
      // iOS 뒤로가기 끌기가 시작되는 폭과 같다.
      width: 20,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragUpdate: swipe.update,
        onHorizontalDragEnd: swipe.end,
        onHorizontalDragCancel: swipe.cancel,
      ),
    );
  }
}
