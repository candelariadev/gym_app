import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../workout/application/my_workouts_controller.dart';
import '../controllers/my_progress_controller.dart';

class MyProgressPage extends StatefulWidget {
  const MyProgressPage({
    super.key,
    this.getProgress,
    this.myWorkoutsController,
  });
  static const routeName = '/advised/progress';
  final GetWorkoutProgress? getProgress;
  final MyWorkoutsController? myWorkoutsController;

  @override
  State<MyProgressPage> createState() => _MyProgressPageState();
}

class _MyProgressPageState extends State<MyProgressPage> {
  late final MyProgressController controller;
  StreamSubscription<void>? _progressChanges;

  @override
  void initState() {
    super.initState();
    controller = MyProgressController(widget.getProgress)..load();
    _progressChanges = widget.getProgress?.invalidations.listen((_) {
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        unawaited(controller.load());
      }
    });
    final workouts = widget.myWorkoutsController;
    if (workouts != null && workouts.workouts.isEmpty && !workouts.isLoading) {
      unawaited(workouts.load());
    }
  }

  @override
  void dispose() {
    unawaited(_progressChanges?.cancel());
    controller.dispose();
    super.dispose();
  }

  String _metric(ProgressMetric metric, AppLocalizations l10n) =>
      switch (metric) {
        ProgressMetric.sets => l10n.progressSets,
        ProgressMetric.repetitions => l10n.progressRepetitions,
        ProgressMetric.weight => l10n.progressWeight,
        ProgressMetric.volume => l10n.progressVolume,
        ProgressMetric.sessions => l10n.progressSessions,
        ProgressMetric.trainingDays => l10n.progressTrainingDays,
      };

  Map<String, String> _exerciseOptions() {
    final workouts = widget.myWorkoutsController;
    if (workouts == null) return const {};
    final options = <String, String>{};
    for (final item in workouts.workouts) {
      for (final day in item.workout.days ?? const <WorkoutDayPlan>[]) {
        for (final exercise in day.exercises) {
          final id = exercise.exerciseId.trim();
          if (id.isNotEmpty) {
            options[id] = exercise.name.trim().isEmpty ? id : exercise.name;
          }
        }
      }
    }
    for (final session in workouts.sessions) {
      for (final exercise in session.exercises) {
        final id = exercise.exerciseId.trim();
        if (id.isNotEmpty) {
          options.putIfAbsent(
            id,
            () =>
                workouts.exerciseMetadata[id]?.displayName?.trim().isNotEmpty ==
                    true
                ? workouts.exerciseMetadata[id]!.displayName!.trim()
                : id,
          );
        }
      }
    }
    return Map.fromEntries(
      options.entries.toList()..sort((a, b) => a.value.compareTo(b.value)),
    );
  }

  Future<void> _selectRange() async {
    final now = DateTime.now();
    final earliest = controller.progress?.earliestDate;
    final firstDate = earliest ?? DateTime(1970);
    final compactRangePicker =
        MediaQuery.sizeOf(context).width < 375 &&
        MediaQuery.textScalerOf(context).scale(20) > 26;
    final range = await showDateRangePicker(
      context: context,
      initialEntryMode: compactRangePicker
          ? DatePickerEntryMode.inputOnly
          : DatePickerEntryMode.calendar,
      builder: (context, child) {
        final theme = Theme.of(context);
        return Theme(
          data: theme.copyWith(
            datePickerTheme: compactRangePicker
                ? theme.datePickerTheme.copyWith(
                    headerHeadlineStyle: theme.textTheme.titleMedium,
                  )
                : null,
            inputDecorationTheme: theme.inputDecorationTheme.copyWith(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.xSmall,
              ),
            ),
          ),
          child: child!,
        );
      },
      firstDate: firstDate,
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: controller.from,
        end: controller.to,
      ),
    );
    if (range == null || !mounted) return;
    if (range.end.difference(range.start).inDays > 365) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).progressRangeTooLong),
        ),
      );
      return;
    }
    controller.from = range.start;
    controller.to = range.end;
    await controller.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final dateFormat = DateFormat.yMMMd(locale);
    final number = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myProgressAction)),
      body: AnimatedBuilder(
        animation: Listenable.merge([
          controller,
          if (widget.myWorkoutsController != null) widget.myWorkoutsController!,
        ]),
        builder: (context, _) {
          final progress = controller.progress;
          final points = progress?.points ?? const <ProgressPoint>[];
          final title = _metric(controller.metric, l10n);
          final exercises = _exerciseOptions();
          final chartPoints = points
              .map(
                (p) => GymChartPoint(
                  label: dateFormat.format(p.date),
                  value: p.value(controller.metric),
                  valueLabel: p.value(controller.metric) == null
                      ? l10n.progressNoMeasurement
                      : number.format(p.value(controller.metric)),
                ),
              )
              .toList();
          return RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.large),
              children: [
                Text(
                  l10n.myProgressActionDescription,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.medium),
                OutlinedButton.icon(
                  onPressed: controller.loading ? null : _selectRange,
                  icon: const Icon(Icons.date_range_outlined),
                  label: Text(
                    '${dateFormat.format(controller.from)} – ${dateFormat.format(controller.to)}',
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                SegmentedButton<ProgressGranularity>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ProgressGranularity.day,
                      label: Text(l10n.progressDaily),
                    ),
                    ButtonSegment(
                      value: ProgressGranularity.week,
                      label: Text(l10n.progressWeekly),
                    ),
                    ButtonSegment(
                      value: ProgressGranularity.month,
                      label: Text(l10n.progressMonthly),
                    ),
                  ],
                  selected: {controller.granularity},
                  onSelectionChanged: controller.loading
                      ? null
                      : (values) {
                          controller.granularity = values.single;
                          controller.load();
                        },
                ),
                const SizedBox(height: AppSpacing.medium),
                if (exercises.isNotEmpty) ...[
                  DropdownButtonFormField<String>(
                    initialValue: controller.exerciseId ?? '',
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: l10n.progressExercise,
                    ),
                    items: [
                      DropdownMenuItem(
                        value: '',
                        child: Text(
                          l10n.progressAllExercises,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      for (final exercise in exercises.entries)
                        DropdownMenuItem(
                          value: exercise.key,
                          child: Text(
                            exercise.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: controller.loading
                        ? null
                        : (value) => controller.selectExercise(value),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                ],
                DropdownButtonFormField<ProgressMetric>(
                  key: ValueKey(controller.metric),
                  initialValue: controller.metric,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l10n.progressMetric),
                  items: ProgressMetric.values
                      .map(
                        (metric) => DropdownMenuItem(
                          value: metric,
                          child: Text(
                            _metric(metric, l10n),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) controller.selectMetric(value);
                  },
                ),
                const SizedBox(height: AppSpacing.medium),
                if (controller.error != null && progress != null)
                  Text(l10n.progressLoadError),
                if (controller.loading && progress != null)
                  LinearProgressIndicator(semanticsLabel: l10n.loadingData),
                if (controller.loading && progress == null)
                  GymLoadingStatus(label: l10n.loadingData)
                else if (controller.error != null && progress == null) ...[
                  Text(
                    controller.error == ProgressError.historyNotAllowed
                        ? l10n.progressHistoryDenied
                        : l10n.progressLoadError,
                  ),
                  TextButton(
                    onPressed: controller.load,
                    child: Text(l10n.progressRetry),
                  ),
                ] else if (points.isEmpty)
                  GymSectionCard(title: title, child: Text(l10n.progressEmpty))
                else ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.medium),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.medium),
                          GymProgressChart(
                            points: chartPoints,
                            title: title,
                            emptyLabel: l10n.progressNoMeasurement,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  _PeriodSummary(points: points, locale: locale),
                  if (progress != null &&
                      widget.myWorkoutsController != null &&
                      !controller.loading)
                    _ExerciseRecords(
                      sessions: widget.myWorkoutsController!.sessions,
                      progress: progress,
                      selected: controller.exerciseId,
                      names: exercises,
                    ),

                  if (points.any((point) => point.unrecordedSessions > 0))
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(l10n.progressLegacyWarning),
                    ),
                  ExpansionTile(
                    title: Text(l10n.progressDetails),
                    children: [
                      for (final point in chartPoints)
                        ListTile(
                          title: Text(point.label),
                          trailing: Text(point.valueLabel),
                        ),
                    ],
                  ),
                ],
                if (progress != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      progress.historyMonths == -1
                          ? l10n.progressUnlimited
                          : l10n.progressHistoryMonths(progress.historyMonths),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  l10n.progressMetricHelp,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PeriodSummary extends StatelessWidget {
  const _PeriodSummary({required this.points, required this.locale});
  final List<ProgressPoint> points;
  final String locale;
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final number = NumberFormat.decimalPattern(locale)
      ..maximumFractionDigits = 1;
    final stats = [
      (
        Icons.fitness_center_rounded,
        l10n.progressSessions,
        points.fold(0, (n, p) => n + p.sessions),
      ),
      (
        Icons.layers_outlined,
        l10n.progressSets,
        points.fold(0, (n, p) => n + p.completedSets),
      ),
      (
        Icons.monitor_weight_outlined,
        l10n.progressVolume,
        points.fold(0.0, (n, p) => n + p.volumeKg),
      ),
      (
        Icons.calendar_today_outlined,
        l10n.progressTrainingDays,
        points.fold(0, (n, p) => n + p.trainingDays),
      ),
    ];
    ProgressPoint? best;
    for (final point in points) {
      final weight = point.maxWeightKg;
      if (weight != null &&
          weight > 0 &&
          (best == null || weight > best.maxWeightKg!)) {
        best = point;
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.periodSummary, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, box) {
            final single =
                box.maxWidth < 280 ||
                MediaQuery.textScalerOf(context).scale(16) > 21;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final stat in stats)
                  SizedBox(
                    width: single ? box.maxWidth : (box.maxWidth - 8) / 2,
                    child: GymSurface(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            stat.$1,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            number.format(stat.$3),
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                          Text(
                            stat.$2,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        if (best != null) ...[
          const SizedBox(height: 10),
          GymSurface(
            child: Row(
              children: [
                Icon(
                  Icons.emoji_events_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.periodBest)),
                Text(
                  l10n.formattedKilograms(number.format(best.maxWeightKg)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _ExerciseRecords extends StatelessWidget {
  const _ExerciseRecords({
    required this.sessions,
    required this.progress,
    required this.selected,
    required this.names,
  });
  final List<WorkoutSession> sessions;
  final WorkoutProgress progress;
  final String? selected;
  final Map<String, String> names;
  @override
  Widget build(BuildContext context) {
    final records = <String, ({double kg, DateTime date})>{};
    for (final session in sessions) {
      final completed = session.completedAt?.toLocal();
      if (session.status != 'COMPLETED' || completed == null) continue;
      final day = DateUtils.dateOnly(completed);
      if (day.isBefore(progress.from) || day.isAfter(progress.to)) continue;
      for (final exercise in session.exercises) {
        final id = exercise.exerciseId;
        if (selected != null && id != selected) continue;
        for (final set in exercise.sets) {
          final kg = set.weightKg;
          if (!set.completed ||
              kg == null ||
              !kg.isFinite ||
              kg <= 0 ||
              kg > 10000 ||
              set.setNumber < 1 ||
              ((set.reps ?? 0) <= 0 && (set.durationSeconds ?? 0) <= 0)) {
            continue;
          }
          final previous = records[id];
          if (previous == null ||
              kg > previous.kg ||
              (kg == previous.kg && completed.isBefore(previous.date))) {
            records[id] = (kg: kg, date: completed);
          }
        }
      }
    }
    if (records.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final dates = DateFormat.MMMd(l10n.localeName);
    final weights = NumberFormat.decimalPattern(l10n.localeName)
      ..maximumFractionDigits = 2;
    final ordered = records.keys.toList()
      ..sort((a, b) => (names[a] ?? a).compareTo(names[b] ?? b));
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: GymSectionCard(
        title: l10n.exercisePeriodRecords,
        child: Column(
          children: [
            for (final id in ordered)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      Icons.emoji_events_outlined,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            names[id] ?? id,
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            dates.format(records[id]!.date),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      l10n.formattedKilograms(weights.format(records[id]!.kg)),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
