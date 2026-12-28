import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:weus/src/presentation/hooks/hooks.dart";

import "../view_models/view_models.dart";

/// 기도 페이지: 공용 기도 시간 재기([usePrayerTimer])를 이 페이지의 ViewModel로 저장한다.
({
  String time,
  double progress,
  bool running,
  bool started,
  void Function() toggle,
  void Function() stop,
  void Function()? reset,
})
usePrayerPage(WidgetRef ref) =>
    usePrayerTimer(save: ref.read(prayerViewModelProvider.notifier).save);
