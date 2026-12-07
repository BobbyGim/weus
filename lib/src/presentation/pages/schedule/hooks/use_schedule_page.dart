import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// 일정을 아직 못 불러왔으면 [loading] (실패하면 빈 달력).
/// [add]면 일정 등록 시트를 바로 띄운다.
({bool loading, VoidCallback? retryShared}) useSchedulePage(
  WidgetRef ref, {
  bool add = false,
}) {
  final data = ref.watch(schedulesProvider);

  final context = useContext();

  useEffect(() {
    if (!add) return null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;

      // 주소에서 add를 지워 탭을 다시 눌러도 시트가 또 열리지 않게 한다.
      context.go("/schedule");

      showScheduleAddSheet(context);
    });

    return null;
  }, [add]);

  return (
    loading: !data.hasValue && !data.hasError,
    // 공동일정을 못 불러왔을 때만 있다: 다시 받아 로컬 일정과 합친다.
    retryShared: ref.watch(sharedSchedulesFailedProvider)
        ? () => ref.invalidate(schedulesProvider)
        : null,
  );
}
