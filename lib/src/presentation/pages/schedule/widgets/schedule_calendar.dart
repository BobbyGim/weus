import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:table_calendar/table_calendar.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/utils/utils.dart";

import "hooks/hooks.dart";
import "schedule_day_cell.dart";

/// 한 달 달력. 날마다 일정 제목을 보여 주고, 날을 누르면 그 날의 일정 시트를 연다.
class ScheduleCalendar extends HookConsumerWidget {
  const ScheduleCalendar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendar = useScheduleCalendar(ref);

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final weekdayStyle = text.labelSmall!.copyWith(
      color: scheme.onSurfaceVariant,
    );

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: TableCalendar(
        locale: "ko_KR",
        firstDay: DateTime.utc(2020),
        lastDay: DateTime.utc(2035, 12, 31),
        focusedDay: calendar.focusedDay,
        currentDay: calendar.today,
        selectedDayPredicate: (day) => isSameDay(day, calendar.selectedDay),
        onDaySelected: calendar.onDaySelected,
        onPageChanged: calendar.onPageChanged,
        availableCalendarFormats: const {CalendarFormat.month: ""},
        weekendDays: const [DateTime.sunday],
        // The 6 week rows share all the height the page has, in every
        // month.
        shouldFillViewport: true,
        sixWeekMonthsEnforced: true,
        daysOfWeekHeight: 32,
        headerStyle: HeaderStyle(
          titleCentered: true,
          titleTextStyle: text.titleLarge!,
          leftChevronIcon: Icon(
            LucideIcons.chevronLeft,
            color: scheme.onSurface,
          ),
          rightChevronIcon: Icon(
            LucideIcons.chevronRight,
            color: scheme.onSurface,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: weekdayStyle,
          weekendStyle: weekdayStyle.copyWith(color: scheme.error),
        ),
        calendarStyle: const CalendarStyle(outsideDaysVisible: false),
        calendarBuilders: CalendarBuilders(
          // table_calendar has one weekend style (Sunday, red), so
          // Saturday gets its blue here; null falls back to the default.
          dowBuilder: (context, day) => day.weekday != DateTime.saturday
              ? null
              : Center(
                  child: Text(
                    formatWeekday(day),
                    style: weekdayStyle.copyWith(color: scheme.primary),
                  ),
                ),
          // Every day cell is ours: number on top, schedule titles under.
          prioritizedBuilder: (context, day, _) => ScheduleDayCell(
            day: day,
            labels: calendar.labelsOn(day),
            isToday: isSameDay(day, calendar.today),
            isSelected: isSameDay(day, calendar.selectedDay),
          ),
        ),
      ),
    );
  }
}
