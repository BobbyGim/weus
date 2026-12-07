import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:table_calendar/table_calendar.dart";
import "package:weus/src/data/data.dart";
import "package:weus/src/domain/domain.dart";
import "package:weus/src/utils/utils.dart";

import "../schedule_day_cell.dart";
import "../schedule_sheet.dart";

bool _isMultiDay(Schedule s) => s.start != s.end;

/// 공동일정 먼저 (가장 위에 보이게).
int _sharedFirst(Schedule a, Schedule b) =>
    (b.isShared ? 1 : 0) - (a.isShared ? 1 : 0);

/// The cell row each multi-day schedule keeps on every day it covers, so its
/// bar stays on one line. 공동일정 먼저, then earlier start, then the longer
/// one; each takes the lowest row not held by a multi-day schedule it overlaps.
Map<Schedule, int> _rowsOf(List<Schedule> schedules) {
  final multiDay = schedules.where(_isMultiDay).toList()
    ..sort((a, b) {
      final byShared = _sharedFirst(a, b);

      if (byShared != 0) return byShared;

      final byStart = a.start.compareTo(b.start);

      return byStart != 0 ? byStart : b.end.compareTo(a.end);
    });

  final rows = <Schedule, int>{};

  for (final s in multiDay) {
    final taken = {
      for (final MapEntry(key: other, value: row) in rows.entries)
        if (!other.end.isBefore(s.start) && !other.start.isAfter(s.end)) row,
    };

    var row = 0;

    while (taken.contains(row)) {
      row++;
    }

    rows[s] = row;
  }

  return rows;
}

/// Schedules covering [day]: 공동일정 먼저, 그 안에서 multi-day ones first.
List<Schedule> _schedulesOn(List<Schedule> schedules, DateTime day) {
  final covering = [
    for (final s in schedules)
      if (!day.isBefore(s.start) && !day.isAfter(s.end)) s,
  ];

  return [
    for (final shared in [true, false]) ...[
      ...covering.where((s) => s.isShared == shared && _isMultiDay(s)),

      ...covering.where((s) => s.isShared == shared && !_isMultiDay(s)),
    ],
  ];
}

/// What [day]'s cell shows, row by row; null is a row left empty to keep a
/// multi-day bar under it on its own row. One-day schedules fill the free
/// rows in order. For a multi-day schedule the label says which cell of its
/// bar this day is, the bar being the days it covers in this week row (Sunday
/// to Saturday) of this month.
List<ScheduleLabel?> _labelsOn(
  List<Schedule> schedules,
  Map<Schedule, int> multiDayRows,
  DateTime day,
) {
  final covering = _schedulesOn(schedules, day);

  final rows = <Schedule?>[];

  for (final s in covering.where(_isMultiDay)) {
    final row = multiDayRows[s]!;

    while (rows.length <= row) {
      rows.add(null);
    }

    rows[row] = s;
  }

  for (final s in covering.where((s) => !_isMultiDay(s))) {
    final free = rows.indexOf(null);

    free == -1 ? rows.add(s) : rows[free] = s;
  }

  final rowStart = day.subtract(Duration(days: day.weekday % 7));

  final rowEnd = rowStart.add(const Duration(days: 6));

  final monthStart = DateTime.utc(day.year, day.month);

  final monthEnd = DateTime.utc(day.year, day.month + 1, 0);

  DateTime latest(List<DateTime> days) =>
      days.reduce((a, b) => a.isAfter(b) ? a : b);

  DateTime earliest(List<DateTime> days) =>
      days.reduce((a, b) => a.isBefore(b) ? a : b);

  return [
    for (final s in rows)
      if (s == null)
        null
      else
        (
          title: s.title,
          isShared: s.isShared,
          isMultiDay: _isMultiDay(s),
          index: day.difference(latest([s.start, rowStart, monthStart])).inDays,
          span:
              earliest([s.end, rowEnd, monthEnd])
                  .difference(latest([s.start, rowStart, monthStart]))
                  .inDays +
              1,
        ),
  ];
}

/// 달력은 오늘(KST)에서 시작하고 오늘을 고른 채로 연다.
/// 날을 한 번 누르면 그 날을 고르고 바로 그 날의 일정 시트를 연다.
({
  DateTime today,
  DateTime focusedDay,
  DateTime selectedDay,
  List<ScheduleLabel?> Function(DateTime day) labelsOn,
  OnDaySelected onDaySelected,
  void Function(DateTime day) onPageChanged,
})
useScheduleCalendar(WidgetRef ref) {
  final context = useContext();

  final schedules = ref.watch(schedulesProvider).value ?? const <Schedule>[];

  final today = formatKstToday();

  final multiDayRows = useMemoized(() => _rowsOf(schedules), [schedules]);

  final selectedDay = useState(today);

  final focusedDay = useState(today);

  void openSheet(DateTime day) => showModalBottomSheet<void>(
    context: context,
    // Over the bottom nav too, not just this tab's navigator.
    useRootNavigator: true,
    // Lets ScheduleSheet set its own height (70% of the screen).
    isScrollControlled: true,
    builder: (_) =>
        ScheduleSheet(day: day, schedules: _schedulesOn(schedules, day)),
  );

  return (
    today: today,
    focusedDay: focusedDay.value,
    selectedDay: selectedDay.value,
    labelsOn: (day) => _labelsOn(schedules, multiDayRows, day),
    // 한 번 누르면 그 날을 고르고 바로 일정을 연다 (첫 탭에 반응이 없어 보이지 않게).
    onDaySelected: (selected, focused) {
      selectedDay.value = selected;

      focusedDay.value = focused;

      openSheet(selected);
    },
    onPageChanged: (day) => focusedDay.value = day,
  );
}
