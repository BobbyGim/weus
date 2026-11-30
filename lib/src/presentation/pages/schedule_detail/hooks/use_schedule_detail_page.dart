import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/presentation/widgets/widgets.dart";
import "package:weus/src/utils/utils.dart";

/// 일정 상세. [schedule]은 불러오는 동안·없는 일정이면 null ([loading]으로 구분).
/// [date]는 하루면 "2026.11.30 (월)", 여러 날이면 "시작 ~ 끝".
/// [edit]·[delete]는 내 일정일 때만 있다 (공동일정은 읽기 전용).
/// 지우면 true를 돌려주며 닫는다 (일정 시트가 목록에서 뺀다).
({
  Schedule? schedule,
  bool loading,
  String date,
  VoidCallback? edit,
  VoidCallback? delete,
})
useScheduleDetailPage(WidgetRef ref, {required int id, required bool shared}) {
  final context = useContext();

  final data = ref.watch(schedulesProvider);

  // 공동일정과 내 일정은 id가 겹칠 수 있어 종류까지 맞춘다.
  final schedule = data.value
      ?.where((s) => s.id == id && s.isShared == shared)
      .firstOrNull;

  Future<void> delete(Schedule schedule) async {
    final ok = await showAppConfirmSheet(
      context,
      title: "일정 삭제",
      message: "삭제한 일정은 되돌릴 수 없어요.",
      action: "삭제",
    );

    if (!ok) return;

    await ref.read(schedulesProvider.notifier).remove(schedule.id);

    if (context.mounted) context.pop(true);
  }

  return (
    schedule: schedule,
    loading: data.isLoading,
    date: schedule == null
        ? ""
        : schedule.start == schedule.end
        ? formatDotDate(schedule.start)
        : "${formatDotDate(schedule.start)} ~ ${formatDotDate(schedule.end)}",
    edit: schedule == null || schedule.isShared
        ? null
        : () => showScheduleAddSheet(context, schedule: schedule),
    delete: schedule == null || schedule.isShared
        ? null
        : () => delete(schedule),
  );
}
