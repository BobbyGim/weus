import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:lucide_icons_flutter/lucide_icons.dart";
import "package:material_ui/material_ui.dart";
import "package:table_calendar/table_calendar.dart";
import "package:weus/src/presentation/theme/theme.dart";
import "package:weus/src/presentation/widgets/widgets.dart";
import "package:weus/src/utils/utils.dart";

import "hooks/hooks.dart";
import "widgets/widgets.dart";

class SchedulePage extends HookConsumerWidget {
  const SchedulePage({super.key, this.add = false});

  /// true면 열자마자 일정 등록 시트를 띄운다 (`/schedule?add=1`, 홈 바로가기·딥링크).
  final bool add;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final schedule = useSchedulePage(ref, add: add);

    // 달력은 화면을 꽉 채워 스크롤이 없으니 헤더는 맨 위에 그냥 둔다.
    if (schedule.loading) {
      return const Column(
        children: [
          AppHeader(),

          Expanded(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }

    final scheme = Theme.of(context).colorScheme;

    final text = Theme.of(context).textTheme;

    final weekdayStyle = text.labelSmall!.copyWith(color: AppColors.gray400);

    final calendar = Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: TableCalendar(
        locale: "ko_KR",
        firstDay: DateTime.utc(2020),
        lastDay: DateTime.utc(2035, 12, 31),
        focusedDay: schedule.focusedDay,
        currentDay: schedule.today,
        selectedDayPredicate: (day) => isSameDay(day, schedule.selectedDay),
        onDaySelected: schedule.onDaySelected,
        onPageChanged: schedule.onPageChanged,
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
            labels: schedule.labelsOn(day),
            isToday: isSameDay(day, schedule.today),
            isSelected: isSameDay(day, schedule.selectedDay),
          ),
        ),
      ),
    );

    return Column(
      children: [
        const AppHeader(),

        Expanded(
          child: Stack(
            children: [
              AppEntrance(path: "/schedule", child: calendar),

              const Positioned(
                right: AppSpacing.lg,
                bottom: AppSpacing.lg,
                child: AppEntrance(
                  path: "/schedule",
                  index: 1,
                  child: ScheduleAddButton(),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
