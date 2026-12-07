import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";

/// 놓았을 때 이전 단계로 넘어가는 끌기 속도 (iOS 뒤로가기 끌기와 비슷하게).
const _flingVelocity = 700.0;

/// 첫 단계에서 이만큼 끌면 화면을 움직이지 않고 바로 나가기를 묻는다.
const _closeDistance = 40.0;

/// 그룹 만들기의 왼쪽 가장자리 끌기. iOS에서만 있다 (아니면 null).
/// 끌면 이전 단계가 손가락을 따라 들어오고, 반 넘게 끌거나 빠르게 튕기면 [onBack]으로
/// 이전 단계로, 아니면 지금 단계로 되돌아온다.
/// 첫 단계에서는 화면이 움직이지 않고, 충분히 끌거나 튕기면 [onClose]를 한 번 부른다.
({
  GestureDragUpdateCallback update,
  GestureDragEndCallback end,
  VoidCallback cancel,
})?
useGroupCreateEdgeSwipe({
  required PageController pages,
  required int step,
  required VoidCallback onBack,
  required VoidCallback onClose,
}) {
  final context = useContext();

  // 첫 단계에서 끈 거리 (나가기를 물을지 정한다).
  final pulled = useRef(0.0);

  if (Theme.of(context).platform != TargetPlatform.iOS) return null;

  // 지금 단계로 되돌아온다 (덜 끌고 놓았을 때).
  void settle() => pages.animateToPage(
    step,
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOutCubic,
  );

  // 손가락을 따라 이전 단계 쪽으로만 움직인다.
  void update(DragUpdateDetails d) {
    if (step == 0) {
      if (pulled.value.isInfinite) return;

      pulled.value = (pulled.value + d.delta.dx).clamp(0, double.infinity);

      if (pulled.value > _closeDistance) {
        // 이번 끌기에서는 다시 묻지 않도록 표시한다.
        pulled.value = double.infinity;

        onClose();
      }

      return;
    }

    final width = pages.position.viewportDimension;

    final current = step * width;

    pages.jumpTo((pages.offset - d.delta.dx).clamp(current - width, current));
  }

  void end(DragEndDetails d) {
    final velocity = d.primaryVelocity ?? 0;

    if (step == 0) {
      // 짧게 튕긴 경우만 여기서 묻는다 (멀리 끈 경우는 이미 물었다).
      if (pulled.value.isFinite && velocity > _flingVelocity) onClose();

      pulled.value = 0;

      return;
    }

    final width = pages.position.viewportDimension;

    final progress = (step * width - pages.offset) / width;

    progress > 0.5 || velocity > _flingVelocity ? onBack() : settle();
  }

  void cancel() {
    if (step == 0) {
      pulled.value = 0;

      return;
    }

    settle();
  }

  return (update: update, end: end, cancel: cancel);
}
