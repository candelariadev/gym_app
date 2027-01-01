import '../../../advised/presentation/widgets/body_measurement_gate.dart';
import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';

import '../../../../core/branding/tenant_branding_controller.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/my_workouts_controller.dart';
import '../../domain/workout_exercise_metadata.dart';
import '../../domain/workout_share_summary.dart';
import 'workout_wallpaper_page.dart';

class WorkoutCalendarView extends StatefulWidget {
  const WorkoutCalendarView({
    super.key,
    required this.controller,
    required this.onLogout,
    this.wallpaperAccess,
    this.onBodyCalendar,
    this.bodyMeasurementsEnabled,
  });

  final MyWorkoutsController controller;
  final VoidCallback onLogout;
  final WorkoutWallpaperAccess? wallpaperAccess;
  final VoidCallback? onBodyCalendar;
  final Future<bool> Function()? bodyMeasurementsEnabled;

  @override
  State<WorkoutCalendarView> createState() => _WorkoutCalendarViewState();
}

class _WorkoutCalendarViewState extends State<WorkoutCalendarView> {
  _CalendarMonth? _selectedMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final months = _availableMonths(
      widget.controller.workouts,
      widget.controller.completedWorkoutDays,
    );
    final currentMonth = _CalendarMonth.fromDate(DateTime.now());
    final selectedMonth = _resolveSelectedMonth(
      requested: _selectedMonth,
      available: months,
      current: currentMonth,
    );
    final completedDays = selectedMonth == null
        ? const <int>{}
        : widget.controller.completedWorkoutDays
              .where(
                (date) =>
                    date.year == selectedMonth.year &&
                    date.month == selectedMonth.month,
              )
              .map((date) => date.day)
              .toSet();

    final completedEntries = selectedMonth == null
        ? const <({WorkoutSession session, DateTime date})>[]
        : _completedEntries(selectedMonth);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendarTabLabel),
        actions: [
          IconButton(
            tooltip: l10n.logoutTooltip,
            onPressed: widget.onLogout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: AppSpacing.small),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: widget.controller.refresh,
          child: ListView(
            key: const Key('workout-history-list'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.large),
            children: [
              if (widget.onBodyCalendar != null &&
                  widget.bodyMeasurementsEnabled != null)
                BodyMeasurementGate(
                  enabled: widget.bodyMeasurementsEnabled!,
                  child: GymSurface(
                    child: Material(
                      type: MaterialType.transparency,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.monitor_weight_outlined),
                        title: Text(l10n.bodyTitle),
                        subtitle: Text(l10n.bodyDescription),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: widget.onBodyCalendar!,
                      ),
                    ),
                  ),
                ),
              if (months.length > 1)
                SizedBox(
                  height: 42,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: months.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final month = months[index];
                      return ChoiceChip(
                        label: Text(_monthLabel(context, month)),
                        selected: month == selectedMonth,
                        onSelected: (selected) {
                          if (!selected) return;
                          setState(() => _selectedMonth = month);
                        },
                      );
                    },
                  ),
                ),
              const SizedBox(height: AppSpacing.medium),
              if (widget.controller.isLoading &&
                  widget.controller.sessions.isEmpty &&
                  widget.controller.workouts.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (selectedMonth == null)
                GymSurface(child: Text(l10n.myAssignedRoutinesEmpty))
              else ...[
                Text(
                  _monthLabel(context, selectedMonth),
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.medium),
                if (selectedMonth == currentMonth) ...[
                  Text(
                    l10n.currentTrainingStreak(
                      _streak(
                        widget.controller.completedWorkoutDays,
                        DateTime.now(),
                      ),
                    ),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                ],
                _CompletedWorkoutCalendar(
                  month: selectedMonth,
                  completedDays: completedDays,
                  restDays: _restDays(
                    selectedMonth,
                    widget.controller.workouts,
                  ),
                  l10n: l10n,
                ),
                const SizedBox(height: AppSpacing.large),
                GymSurface(
                  child: Row(
                    children: [
                      Icon(
                        Icons.fitness_center_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.calendarMonthSummary(completedDays.length),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.medium),
                _historyList(context, completedEntries),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<({WorkoutSession session, DateTime date})> _completedEntries(
    _CalendarMonth month,
  ) {
    final entries = <({WorkoutSession session, DateTime date})>[];
    for (final session in widget.controller.sessions) {
      if (WorkoutSessionStatus.fromString(session.status) !=
          WorkoutSessionStatus.completed) {
        continue;
      }
      final date = (session.completedAt ?? session.startedAt)?.toLocal();
      if (date != null &&
          date.year == month.year &&
          date.month == month.month) {
        entries.add((session: session, date: date));
      }
    }
    return entries..sort((a, b) => b.date.compareTo(a.date));
  }

  Widget _historyList(
    BuildContext context,
    List<({WorkoutSession session, DateTime date})> entries,
  ) {
    final l10n = AppLocalizations.of(context);
    final names = {
      for (final item in widget.controller.workouts)
        item.workout.routineId: item.workout.name,
    };
    final format = DateFormat.yMMMd(l10n.localeName);
    final access = widget.wallpaperAccess;
    return GymSectionCard(
      title: l10n.workoutHistoryCompleted,
      child: entries.isEmpty
          ? Text(l10n.workoutHistoryMonthEmpty)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var i = 0; i < entries.length; i++) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      names[entries[i].session.routineId] ??
                          l10n.workoutHistoryRoutineFallback,
                    ),
                    subtitle: Text(format.format(entries[i].date)),
                    trailing: access == null
                        ? null
                        : IconButton(
                            tooltip: l10n.workoutHistoryGenerateWallpaper,
                            icon: const Icon(Icons.image_outlined),
                            onPressed: () => _openWallpaper(
                              context,
                              entries[i].session,
                              entries[i].date,
                              names[entries[i].session.routineId] ??
                                  l10n.workoutHistoryRoutineFallback,
                              access,
                            ),
                          ),
                  ),
                ],
              ],
            ),
    );
  }

  void _openWallpaper(
    BuildContext context,
    WorkoutSession session,
    DateTime date,
    String routineName,
    WorkoutWallpaperAccess access,
  ) {
    final summary = WorkoutShareSummary.fromCompletedSession(
      session,
      routineName: routineName,
      completedAt: date,
      exerciseName: (id) => widget.controller.exerciseMetadata.nameFor(id),
    );
    final branding = TenantBrandingScope.of(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => WorkoutWallpaperPage(
          summary: summary,
          branding: branding,
          sessionId: session.id,
          access: access,
        ),
      ),
    );
  }
}

class _CompletedWorkoutCalendar extends StatelessWidget {
  const _CompletedWorkoutCalendar({
    required this.month,
    required this.completedDays,
    required this.restDays,
    required this.l10n,
  });

  final _CalendarMonth month;
  final Set<int> completedDays, restDays;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final narrowDays = MaterialLocalizations.of(context).narrowWeekdays;
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final firstWeekday = DateTime(month.year, month.month).weekday - 1;
    final totalCells = firstWeekday + daysInMonth;
    final weekdayLabels = [
      l10n.weekdayMonday,
      l10n.weekdayTuesday,
      l10n.weekdayWednesday,
      l10n.weekdayThursday,
      l10n.weekdayFriday,
      l10n.weekdaySaturday,
      l10n.weekdaySunday,
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          children: [
            Row(
              children: weekdayLabels
                  .asMap()
                  .entries
                  .map(
                    (entry) => Expanded(
                      child: Text(
                        narrowDays[(entry.key + 1) % 7],
                        semanticsLabel: entry.value,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
            const SizedBox(height: AppSpacing.small),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisExtent: 48,
                mainAxisSpacing: 6,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                if (index < firstWeekday) return const SizedBox.shrink();

                final day = index - firstWeekday + 1;
                final completed = completedDays.contains(day);
                final rest = !completed && restDays.contains(day);
                final today = DateUtils.isSameDay(
                  DateTime.now(),
                  DateTime(month.year, month.month, day),
                );
                return Semantics(
                  label: [
                    MaterialLocalizations.of(
                      context,
                    ).formatFullDate(DateTime(month.year, month.month, day)),
                    if (today) l10n.inboxToday,
                    if (completed) l10n.activityDayCompleted,
                    if (rest) l10n.plannedRestDay,
                  ].join(', '),
                  excludeSemantics: true,
                  child: Container(
                    decoration: BoxDecoration(
                      color: completed
                          ? colors.primaryContainer
                          : colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: today ? colors.primary : colors.outlineVariant,
                        width: today ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '$day',
                              style: TextStyle(
                                color: completed
                                    ? colors.onPrimaryContainer
                                    : colors.onSurface,
                              ),
                            ),
                          ),
                        ),
                        if (completed)
                          Icon(
                            Icons.fitness_center_rounded,
                            color: colors.onPrimaryContainer,
                            size: 14,
                          )
                        else if (rest)
                          Icon(
                            Icons.bedtime_outlined,
                            size: 14,
                            color: colors.onSurfaceVariant,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        child: Icon(Icons.fitness_center_rounded, size: 14),
                      ),
                      TextSpan(text: '  ${l10n.activityDayCompleted}'),
                    ],
                  ),
                ),
                if (restDays.isNotEmpty)
                  Text.rich(
                    TextSpan(
                      children: [
                        const WidgetSpan(
                          child: Icon(Icons.bedtime_outlined, size: 14),
                        ),
                        TextSpan(text: '  ${l10n.plannedRestDay}'),
                      ],
                    ),
                  ),
                Text.rich(
                  TextSpan(
                    children: [
                      const WidgetSpan(
                        child: Icon(Icons.radio_button_unchecked, size: 14),
                      ),
                      TextSpan(text: '  ${l10n.inboxToday}'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

int _streak(List<DateTime> completedDays, DateTime now) {
  final days = completedDays.map(DateUtils.dateOnly).toSet();
  var cursor = DateUtils.dateOnly(now);
  if (!days.contains(cursor)) {
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  var count = 0;
  while (days.contains(cursor)) {
    count++;
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return count;
}

Set<int> _restDays(_CalendarMonth month, List<AdvisedWorkoutItem> routines) {
  final scheduled = <int>{}, covered = <int>{};
  final last = DateUtils.getDaysInMonth(month.year, month.month);
  for (final item in routines) {
    final routine = item.workout;
    final start = routine.startDate;
    final week = routine.days;
    if (start == null || week == null || week.isEmpty) continue;
    final end =
        routine.endDate ??
        ((routine.durationWeeks ?? 0) > 0
            ? DateTime(
                start.year,
                start.month,
                start.day + routine.durationWeeks! * 7 - 1,
              )
            : null);
    if (end == null) continue;
    final weekdays = {
      for (final plan in week)
        if (plan.exercises.isNotEmpty) plan.day.index + 1,
    };
    if (weekdays.isEmpty) continue;
    for (var n = 1; n <= last; n++) {
      final date = DateTime(month.year, month.month, n);
      if (date.isBefore(DateUtils.dateOnly(start)) ||
          date.isAfter(DateUtils.dateOnly(end))) {
        continue;
      }
      covered.add(n);
      if (weekdays.contains(date.weekday)) scheduled.add(n);
    }
  }
  return covered.difference(scheduled);
}

List<_CalendarMonth> _availableMonths(
  List<AdvisedWorkoutItem> items,
  List<DateTime> completedDays,
) {
  final months = {
    _CalendarMonth.fromDate(DateTime.now()),
    ...completedDays.map(_CalendarMonth.fromDate),
  };

  for (final item in items) {
    final startDate = item.workout.startDate;
    if (startDate == null) continue;

    final start = DateTime(startDate.year, startDate.month);
    final explicitEnd = item.workout.endDate;
    final durationWeeks = item.workout.durationWeeks;
    final calculatedEnd =
        explicitEnd ??
        (durationWeeks != null && durationWeeks > 0
            ? startDate.add(Duration(days: durationWeeks * 7 - 1))
            : startDate);
    final end = DateTime(calculatedEnd.year, calculatedEnd.month);

    var cursor = start;
    while (!cursor.isAfter(end)) {
      months.add(_CalendarMonth.fromDate(cursor));
      cursor = DateTime(cursor.year, cursor.month + 1);
    }
  }

  final ordered = months.toList()
    ..sort((left, right) {
      final yearComparison = left.year.compareTo(right.year);
      return yearComparison != 0
          ? yearComparison
          : left.month.compareTo(right.month);
    });
  return ordered;
}

_CalendarMonth? _resolveSelectedMonth({
  required _CalendarMonth? requested,
  required List<_CalendarMonth> available,
  required _CalendarMonth current,
}) {
  if (available.isEmpty) return null;
  if (requested != null && available.contains(requested)) return requested;
  if (available.contains(current)) return current;
  return available.last;
}

String _monthLabel(BuildContext context, _CalendarMonth month) {
  return MaterialLocalizations.of(
    context,
  ).formatMonthYear(DateTime(month.year, month.month));
}

class _CalendarMonth {
  const _CalendarMonth(this.year, this.month);

  factory _CalendarMonth.fromDate(DateTime date) {
    return _CalendarMonth(date.year, date.month);
  }

  final int year;
  final int month;

  @override
  bool operator ==(Object other) {
    return other is _CalendarMonth &&
        year == other.year &&
        month == other.month;
  }

  @override
  int get hashCode => Object.hash(year, month);
}
