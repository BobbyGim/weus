import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/presentation/widgets/widgets.dart";

/// 일정을 아직 못 불러왔으면 [loading] (실패하면 빈 달력).
/// [add]면 일정 등록 시트를 바로 띄운다.
/// 공동일정을 못 불러왔으면 "다시 시도"가 달린 토스트로 알린다.
({bool loading}) useSchedulePage(WidgetRef ref, {bool add = false}) {
  final data = ref.watch(schedulesProvider);

  final sharedFailed = ref.watch(sharedSchedulesFailedProvider);

  final context = useContext();

  // 다시 받아 로컬 일정과 합치고, 또 실패하면 토스트를 다시 띄운다
  // (실패 값이 true 그대로라 아래 effect가 다시 돌지 않는다).
  void warnShared() => showAppSnackBar(
    context,
    "공동일정을 불러오지 못했어요",
    action: SnackBarAction(
      label: "다시 시도",
      onPressed: () async {
        ref.invalidate(schedulesProvider);

        await ref.read(schedulesProvider.future);

        if (context.mounted && ref.read(sharedSchedulesFailedProvider)) {
          warnShared();
        }
      },
    ),
  );

  useEffect(() {
    if (!sharedFailed) return null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) warnShared();
    });

    return null;
  }, [sharedFailed]);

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

  return (loading: !data.hasValue && !data.hasError);
}
