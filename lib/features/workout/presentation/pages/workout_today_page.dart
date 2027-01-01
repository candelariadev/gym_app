import 'package:flutter/material.dart';

import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart' as workouts_pkg;
import '../../../../l10n/app_localizations.dart';
import '../../../coach/presentation/widgets/routine_management_actions.dart';
import '../../../../core/branding/tenant_branding_controller.dart';
import '../../application/my_workouts_controller.dart';
import '../../application/workout_session_store.dart';
import '../../domain/workout_exercise_metadata.dart';
import '../../domain/workout_session_data.dart';
import '../widgets/routine_muscle_preview.dart';
import 'workout_session_page.dart';
import 'training_tour_page.dart';

class WorkoutTodayPage extends StatefulWidget {
  const WorkoutTodayPage({
    super.key,
    required this.myWorkoutsController,
    required this.store,
    this.manageWorkouts,
    this.selfUserId,
    this.loadTrainingTour,
  });

  final MyWorkoutsController myWorkoutsController;
  final WorkoutSessionStore store;
  final workouts_pkg.WorkoutManagementPort? manageWorkouts;
  final String? selfUserId;
  final workouts_pkg.LoadTrainingTour? loadTrainingTour;

  static const routeName = '/workout-today';

  @override
  State<WorkoutTodayPage> createState() => _WorkoutTodayPageState();
}

class _WorkoutTodayPageState extends State<WorkoutTodayPage> {
  _MonthKey? _selectedMonthKey;

  @override
  void initState() {
    super.initState();
    widget.myWorkoutsController.addListener(_onControllerUpdated);
    _loadRoutines();
  }

  Future<void> _loadRoutines() async {
    final controller = widget.myWorkoutsController;
    await controller.load();
    if (mounted &&
        widget.manageWorkouts != null &&
        controller.workouts.any((item) => item.workout.callerId == null)) {
      await controller.refresh();
    }
  }

  @override
  void dispose() {
    widget.myWorkoutsController.removeListener(_onControllerUpdated);
    super.dispose();
  }

  void _onControllerUpdated() {
    // Metadata is intentionally loaded after the routine so offline content
    // opens immediately. Hydrate an already-open session when media arrives.
    widget.store.applyExerciseMetadata(
      widget.myWorkoutsController.exerciseMetadata,
    );
    if (mounted) setState(() {});
  }

  Future<void> _onRoutineActionPressed(AdvisedWorkoutItem item) async {
    final controller = widget.myWorkoutsController;
    if (controller.isActionRunning ||
        controller.isRoutineBusy(item.workout.routineId)) {
      return;
    }
    if (item.activeSession != null) {
      _openActiveSession(item);
      return;
    }
    if (!item.canStartRoutine || item.availableDayPlans.isEmpty) return;

    final day = await _openRoutinePicker(item);
    if (mounted && day != null) await _startRoutine(item, day);
  }

  Widget? _managementActions(
    workouts_pkg.Workout workout, {
    required VoidCallback onChanged,
  }) {
    final management = widget.manageWorkouts;
    final userId = widget.selfUserId;
    if (management == null ||
        userId == null ||
        workout.userId != userId ||
        workout.callerId != userId) {
      return null;
    }
    return RoutineManagementActions(
      workout: workout,
      management: management,
      onChanged: onChanged,
    );
  }

  Future<void> _openRoutineDetails(AdvisedWorkoutItem item) async {
    final l10n = AppLocalizations.of(context);
    final controller = widget.myWorkoutsController;
    final canRun = item.canStartRoutine || item.hasActiveSession;
    final busy =
        controller.isActionRunning ||
        controller.isRoutineBusy(item.workout.routineId);
    final result = await showModalBottomSheet<_RoutineDetailResult>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.75,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.routineDetailTitle,
                  style: Theme.of(
                    sheetContext,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xSmall),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.workout.name,
                        style: Theme.of(sheetContext).textTheme.titleMedium,
                      ),
                    ),
                    ?_managementActions(
                      item.workout,
                      onChanged: () => Navigator.of(
                        sheetContext,
                      ).pop(_RoutineDetailResult.changed),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                if (widget.loadTrainingTour case final load?)
                  TextButton.icon(
                    icon: const Icon(Icons.tour_outlined),
                    label: Text(l10n.trainingTourTitle),
                    onPressed: () {
                      final day =
                          item.todayPlan ?? item.availableDayPlans.firstOrNull;
                      final exercise = day?.exercises.firstOrNull;
                      final facts = trainingTourFacts(
                        l10n,
                        name: item.workout.name,
                        weeks: item.workout.durationWeeks,
                        day: day == null
                            ? null
                            : _dayLabelFromApiValue(
                                day.day.apiValue,
                                l10n: l10n,
                              ),
                        exercise: exercise?.name,
                        sets: exercise?.sets,
                        reps: exercise == null
                            ? null
                            : workouts_pkg.WorkoutSetTarget.repetitionRange(
                                exercise.seriesTargets,
                                exercise.reps,
                              ),
                        rest: exercise?.restSeconds,
                        notes: exercise?.notes,
                      );
                      Navigator.of(sheetContext).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TrainingTourPage(
                            load: load,
                            screen: workouts_pkg.TrainingTourScreen.routine,
                            facts: facts,
                          ),
                        ),
                      );
                    },
                  ),
                Flexible(
                  child: SingleChildScrollView(
                    child: ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) {
                        // The catalog can answer while the sheet is open.
                        final days = item
                            .withExerciseNames(controller.exerciseMetadata)
                            .availableDayPlans;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            RoutineMusclePreview(
                              days: days,
                              metadata: controller.exerciseMetadata,
                              loading: controller.isLoadingExerciseMetadata,
                              onRetry: controller.retryExerciseMetadata,
                            ),
                            const SizedBox(height: AppSpacing.large),
                            _WorkoutDaySummaryList(
                              workoutDays: days,
                              l10n: l10n,
                              maxVisibleDays: null,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                if (canRun) ...[
                  const SizedBox(height: AppSpacing.medium),
                  SizedBox(
                    width: double.infinity,
                    child: _WorkoutPrimaryAction(
                      continuing: item.hasActiveSession,
                      onPressed: busy
                          ? null
                          : () => Navigator.of(
                              sheetContext,
                            ).pop(_RoutineDetailResult.start),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    if (!mounted) return;
    switch (result) {
      case _RoutineDetailResult.changed:
        await controller.load();
      case _RoutineDetailResult.start:
        await _onRoutineActionPressed(item);
      case null:
        break;
    }
  }

  Future<void> _startRoutine(
    AdvisedWorkoutItem item,
    workouts_pkg.WorkoutDay scheduledDay,
  ) async {
    final started = await widget.myWorkoutsController.startRoutine(
      item,
      scheduledDay: scheduledDay,
    );
    if (!mounted || started == null) return;

    final sessionData = _resolveSessionData(
      item: item,
      session: started,
      exerciseMetadata: widget.myWorkoutsController.exerciseMetadata,
      l10n: AppLocalizations.of(context),
    );
    widget.store.restoreOrReplaceSession(sessionData);

    Navigator.of(context).pushNamed(
      WorkoutSessionPage.routeName,
      arguments: WorkoutExerciseArgs(session: sessionData, exerciseIndex: 0),
    );
  }

  Future<workouts_pkg.WorkoutDay?> _openRoutinePicker(AdvisedWorkoutItem item) {
    final l10n = AppLocalizations.of(context);
    final workout = item.workout.name;
    final dayPlans = item.availableDayPlans;

    return showModalBottomSheet<workouts_pkg.WorkoutDay>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 460),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(workout, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    l10n.workoutDaysCount(dayPlans.length),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.chooseWorkoutDay,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: dayPlans.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final plan = dayPlans[index];
                        final dayLabel = _dayLabelFromApiValue(
                          plan.day.apiValue,
                          l10n: l10n,
                        );

                        return _WorkoutDayStartCard(
                          dayLabel: dayLabel,
                          subtitle: _daySummary(plan, l10n: l10n),
                          onTap: () => Navigator.of(sheetContext).pop(plan.day),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _pauseRoutine(AdvisedWorkoutItem item) {
    () async {
      await widget.myWorkoutsController.pauseRoutine(item);
    }();
  }

  void _finishRoutine(AdvisedWorkoutItem item) {
    _openActiveSession(item, finishOnOpen: true);
  }

  void _openActiveSession(
    AdvisedWorkoutItem item, {
    bool finishOnOpen = false,
  }) {
    final activeSession = item.activeSession;
    if (activeSession == null) return;

    final sessionData = _resolveSessionData(
      item: item,
      session: activeSession,
      exerciseMetadata: widget.myWorkoutsController.exerciseMetadata,
      l10n: AppLocalizations.of(context),
    );
    widget.store.restoreOrReplaceSession(sessionData);
    Navigator.of(context).pushNamed(
      WorkoutSessionPage.routeName,
      arguments: WorkoutExerciseArgs(
        session: sessionData,
        exerciseIndex: 0,
        finishOnOpen: finishOnOpen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final workouts = widget.myWorkoutsController.workouts;
    final isLoading = widget.myWorkoutsController.isLoading;
    final workouts_pkg.WorkoutErrorCode? error =
        widget.myWorkoutsController.errorCode;
    final now = DateTime.now();

    final monthIndexed = <_MonthKey, List<AdvisedWorkoutItem>>{};
    for (final item in workouts) {
      final month = _toMonthKey(item.workout.startDate);
      monthIndexed.putIfAbsent(month, () => []).add(item);
    }

    final monthKeys = _orderedMonthKeys(monthIndexed.keys.toList());
    final currentMonthKey = _toMonthKey(now);
    final selectedHomeMonth = _resolveSelectedMonthKey(
      requestedMonth: _selectedMonthKey,
      availableMonths: monthKeys,
      fallbackMonth: currentMonthKey,
    );
    final selectedMonthWorkouts = selectedHomeMonth == null
        ? const <AdvisedWorkoutItem>[]
        : monthIndexed[selectedHomeMonth] ?? const [];
    final content = _WorkoutRoutinesContent(
      l10n: l10n,
      isLoading: isLoading,
      error: error,
      onRetry: error == null ? null : widget.myWorkoutsController.refresh,
      monthKeys: monthKeys,
      selectedMonth: selectedHomeMonth,
      onSelectMonth: (month) => setState(() {
        _selectedMonthKey = month;
      }),
      workouts: selectedMonthWorkouts,
      isBusy: widget.myWorkoutsController.isActionRunning,
      isRoutineBusy: widget.myWorkoutsController.isRoutineBusy,
      onStart: _onRoutineActionPressed,
      onDetails: _openRoutineDetails,
      managementActionsFor: (workout) => _managementActions(
        workout,
        onChanged: widget.myWorkoutsController.load,
      ),
      onPause: _pauseRoutine,
      onFinish: _finishRoutine,
    );

    return Scaffold(body: SafeArea(child: content));
  }

  WorkoutSessionData _resolveSessionData({
    required AdvisedWorkoutItem item,
    required workouts_pkg.WorkoutSession session,
    required Map<String, WorkoutExerciseMetadata> exerciseMetadata,
    required AppLocalizations l10n,
  }) {
    final plannedById = <String, workouts_pkg.WorkoutExercise>{};
    final activeDay = _resolvePlannedDay(item, session);
    final previousSets = workouts_pkg.previousWorkoutSets(
      current: session,
      history: widget.myWorkoutsController.sessions,
    );

    for (final workouts_pkg.WorkoutExercise exercise
        in activeDay?.exercises ?? const <workouts_pkg.WorkoutExercise>[]) {
      final id = _normalizedExerciseId(exercise.exerciseId);
      if (id.isNotEmpty) {
        plannedById[id] = exercise;
      }
    }

    final mapped = <WorkoutExercise>[];
    var order = 1;

    if (session.exercises.isNotEmpty) {
      for (final workouts_pkg.WorkoutSessionExercise sessionExercise
          in session.exercises) {
        final normalizedId = _normalizedExerciseId(sessionExercise.exerciseId);
        final metadata = exerciseMetadata[normalizedId];
        final prescriptionExercise = plannedById[normalizedId];

        final exerciseName = exerciseMetadata.nameFor(
          sessionExercise.exerciseId,
          current: prescriptionExercise?.name,
        );

        final focus = _firstNotBlank([
          prescriptionExercise?.notes,
          metadata?.notes,
        ]);

        mapped.add(
          WorkoutExercise(
            order: order++,
            exerciseId: sessionExercise.exerciseId,
            name: exerciseName,
            focus: focus,
            metadata: metadata,
            seriesCount: sessionExercise.sets.fold<int>(
              sessionExercise.plannedSets ?? 0,
              (count, set) => set.setNumber > count ? set.setNumber : count,
            ),
            recordedSets: sessionExercise.sets,
            previousSets: previousSets[sessionExercise.exerciseId] ?? const {},
            plannedRestSeconds:
                sessionExercise.plannedRestSeconds ??
                prescriptionExercise?.restSeconds,
            trainingMethodId: sessionExercise.trainingMethodId,
            seriesTargets: sessionExercise.seriesTargets,
            methodSettings: sessionExercise.methodSettings,
            isCompleted: sessionExercise.isCompleted,
            repetitionRange: workouts_pkg.WorkoutSetTarget.repetitionRange(
              sessionExercise.seriesTargets,
              sessionExercise.plannedReps,
            ),
            imageUrl: metadata?.imageUrl,
          ),
        );
      }
    } else if (activeDay != null) {
      for (final workouts_pkg.WorkoutExercise plannedExercise
          in activeDay.exercises) {
        final normalizedId = _normalizedExerciseId(plannedExercise.exerciseId);
        final metadata = exerciseMetadata[normalizedId];

        mapped.add(
          WorkoutExercise(
            order: order++,
            exerciseId: plannedExercise.exerciseId,
            name: exerciseMetadata.nameFor(
              plannedExercise.exerciseId,
              current: plannedExercise.name,
            ),
            focus: _firstNotBlank([plannedExercise.notes, metadata?.notes]),
            metadata: metadata,
            seriesCount: plannedExercise.sets,
            previousSets: previousSets[plannedExercise.exerciseId] ?? const {},
            plannedRestSeconds: plannedExercise.restSeconds,
            trainingMethodId: plannedExercise.trainingMethodId,
            seriesTargets: plannedExercise.seriesTargets,
            methodSettings: plannedExercise.methodSettings,
            repetitionRange: workouts_pkg.WorkoutSetTarget.repetitionRange(
              plannedExercise.seriesTargets,
              plannedExercise.reps,
            ),
            imageUrl: metadata?.imageUrl,
          ),
        );
      }
    }

    final totalSeries = mapped.fold<int>(
      0,
      (total, exercise) => total + exercise.seriesCount,
    );

    return WorkoutSessionData(
      sessionId: session.id,
      routineName: item.workout.name,
      dayTitle: _dayLabelFromApiValue(session.scheduledDay, l10n: l10n),
      estimatedDurationMinutes: (session.totalDurationSeconds ?? 0) ~/ 60,
      totalSeries: totalSeries,
      exercises: mapped,
      status: session.status,
      scheduledDay: session.scheduledDay,
      startedAt: session.startedAt,
      completedAt: session.completedAt,
      totalDurationSeconds: session.totalDurationSeconds,
    );
  }

  workouts_pkg.WorkoutDayPlan? _resolvePlannedDay(
    AdvisedWorkoutItem item,
    workouts_pkg.WorkoutSession session,
  ) {
    final scheduledDay = workouts_pkg.WorkoutDay.fromApiValue(
      session.scheduledDay,
    );

    final workoutDays = item.workout.days;
    if (scheduledDay == null || workoutDays == null || workoutDays.isEmpty) {
      return item.todayPlan;
    }

    return workoutDays.firstWhere(
      (plan) => plan.day == scheduledDay,
      orElse: () => item.todayPlan ?? workoutDays.first,
    );
  }
}

class _WorkoutRoutinesContent extends StatelessWidget {
  const _WorkoutRoutinesContent({
    required this.l10n,
    required this.isLoading,
    required this.error,
    required this.onRetry,
    required this.monthKeys,
    required this.selectedMonth,
    required this.onSelectMonth,
    required this.workouts,
    required this.isBusy,
    required this.isRoutineBusy,
    required this.onStart,
    required this.onDetails,
    required this.managementActionsFor,
    required this.onPause,
    required this.onFinish,
  });

  final AppLocalizations l10n;
  final bool isLoading;
  final workouts_pkg.WorkoutErrorCode? error;
  final VoidCallback? onRetry;
  final List<_MonthKey> monthKeys;
  final _MonthKey? selectedMonth;
  final void Function(_MonthKey) onSelectMonth;
  final List<AdvisedWorkoutItem> workouts;
  final bool isBusy;
  final bool Function(String) isRoutineBusy;
  final void Function(AdvisedWorkoutItem) onStart;
  final void Function(AdvisedWorkoutItem) onDetails;
  final Widget? Function(workouts_pkg.Workout) managementActionsFor;
  final void Function(AdvisedWorkoutItem) onPause;
  final void Function(AdvisedWorkoutItem) onFinish;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return GymScrollablePage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GymBrandedHeader(
            title: TenantBrandingScope.of(context).brandName,
            onBack: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            MaterialLocalizations.of(context).formatFullDate(now),
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            l10n.assignedRoutinesTitle,
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(l10n.todayWorkoutActionDescription),
          const SizedBox(height: AppSpacing.medium),
          _MonthSelector(
            months: monthKeys,
            selected: selectedMonth,
            onSelected: onSelectMonth,
          ),
          const SizedBox(height: AppSpacing.medium),
          if (isLoading && workouts.isEmpty)
            Center(child: GymLoadingStatus(label: l10n.loadingData))
          else if (workouts.isEmpty)
            _EmptyWorkoutState(
              hasError: error != null,
              error: error?.name,
              onRetry: error == null ? null : onRetry,
              label: l10n.myAssignedRoutinesEmpty,
              description: error == null ? l10n.assignedRoutinesSubtitle : null,
            )
          else ...[
            _WorkoutSection(
              title: selectedMonth?.label ?? _monthLabel(now),
              workouts: workouts,
              onStart: onStart,
              onDetails: onDetails,
              managementActionsFor: managementActionsFor,
              onPause: onPause,
              onFinish: onFinish,
              isBusy: isBusy,
              isRoutineBusy: isRoutineBusy,
              l10n: l10n,
            ),
          ],
        ],
      ),
    );
  }
}

enum _RoutineDetailResult { changed, start }

class _WorkoutSection extends StatelessWidget {
  const _WorkoutSection({
    required this.title,
    required this.workouts,
    required this.onStart,
    required this.onDetails,
    required this.managementActionsFor,
    required this.onPause,
    required this.onFinish,
    required this.isBusy,
    required this.isRoutineBusy,
    required this.l10n,
  });

  final String title;
  final List<AdvisedWorkoutItem> workouts;
  final void Function(AdvisedWorkoutItem) onStart;
  final void Function(AdvisedWorkoutItem) onDetails;
  final Widget? Function(workouts_pkg.Workout) managementActionsFor;
  final void Function(AdvisedWorkoutItem) onPause;
  final void Function(AdvisedWorkoutItem) onFinish;
  final bool isBusy;
  final bool Function(String) isRoutineBusy;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.small),
        ...workouts.map(
          (item) => Padding(
            key: ValueKey(item.workout.routineId),
            padding: const EdgeInsets.only(bottom: AppSpacing.medium),
            child: _WorkoutRoutineCard(
              item: item,
              isBusy: isBusy || isRoutineBusy(item.workout.routineId),
              detailActionLabel: l10n.viewRoutineDetails,
              managementActions: managementActionsFor(item.workout),
              onStart: () {
                onStart(item);
              },
              onDetails: () {
                onDetails(item);
              },
              onPause: () {
                onPause(item);
              },
              onFinish: () {
                onFinish(item);
              },
              l10n: l10n,
            ),
          ),
        ),
      ],
    );
  }
}

class _WorkoutRoutineCard extends StatelessWidget {
  const _WorkoutRoutineCard({
    required this.item,
    required this.isBusy,
    required this.detailActionLabel,
    this.managementActions,
    required this.onStart,
    required this.onDetails,
    required this.onPause,
    required this.onFinish,
    required this.l10n,
  });

  final AdvisedWorkoutItem item;
  final bool isBusy;
  final String detailActionLabel;
  final Widget? managementActions;
  final VoidCallback onStart;
  final VoidCallback onDetails;
  final VoidCallback onPause;
  final VoidCallback onFinish;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasActiveSession = item.activeSession != null;
    final title = item.workout.name;
    final exerciseCount =
        item.workout.days?.expand((day) => day.exercises).length ?? 0;
    final totalDays = item.availableDayPlans.length;
    final plannedDays = item.availableDayPlans;

    final canOpenSession = item.canStartRoutine || hasActiveSession;

    return Semantics(
      button: true,
      label: title,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onDetails,
        child: GymSurface(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.workoutDaysCount(totalDays),
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          '$exerciseCount ${l10n.exercisesLabel}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      ?managementActions,
                      _RoutineStatusBadge(
                        isActive: item.isInProgress,
                        isPaused: item.isPaused,
                        l10n: l10n,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.medium),
              _WorkoutDaySummaryList(
                workoutDays: plannedDays,
                l10n: l10n,
                maxVisibleDays: 2,
              ),
              const SizedBox(height: AppSpacing.medium),
              Wrap(
                spacing: AppSpacing.medium,
                runSpacing: AppSpacing.small,
                children: [
                  if (canOpenSession)
                    _WorkoutPrimaryAction(
                      continuing: hasActiveSession,
                      onPressed: isBusy ? null : onStart,
                    ),
                  OutlinedButton(
                    onPressed: onDetails,
                    child: Text(detailActionLabel),
                  ),
                  if (hasActiveSession)
                    OutlinedButton(
                      onPressed: isBusy ? null : onPause,
                      child: Text(l10n.pauseLabel),
                    ),
                  if (hasActiveSession)
                    OutlinedButton(
                      onPressed: isBusy ? null : onFinish,
                      child: Text(l10n.commonFinish),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkoutPrimaryAction extends StatelessWidget {
  const _WorkoutPrimaryAction({required this.continuing, this.onPressed});

  final bool continuing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.play_arrow_rounded),
      label: Text(
        continuing ? l10n.continueWorkoutAction : l10n.startWorkoutAction,
      ),
    );
  }
}

class _WorkoutDaySummaryList extends StatelessWidget {
  const _WorkoutDaySummaryList({
    required this.workoutDays,
    required this.l10n,
    this.maxVisibleDays = 2,
  });

  final List<workouts_pkg.WorkoutDayPlan> workoutDays;
  final AppLocalizations l10n;
  final int? maxVisibleDays;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orderedDays = workoutDays
        .where((plan) => plan.exercises.isNotEmpty)
        .toList(growable: false);
    final max = maxVisibleDays;
    final visibleDays = (max == null || max <= 0 || max >= orderedDays.length)
        ? orderedDays
        : orderedDays.take(max).toList(growable: false);

    if (orderedDays.isEmpty) {
      return Text(
        l10n.noExercisesFound,
        style: theme.textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ...visibleDays.map((plan) {
          final dayLabel = _dayLabelFromApiValue(plan.day.apiValue, l10n: l10n);
          final exerciseNames = plan.exercises
              .take(2)
              .map((exercise) => exercise.name)
              .toList(growable: false);
          final additionalCount = plan.exercises.length - exerciseNames.length;
          final subtitle = additionalCount > 0
              ? '${exerciseNames.join(", ")} + $additionalCount'
              : exerciseNames.join(', ');
          final showFullDetails = maxVisibleDays == null;

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  dayLabel,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.routineDayExerciseCount(plan.exercises.length),
                  style: theme.textTheme.bodySmall,
                ),
                if (showFullDetails)
                  ...plan.exercises.map(
                    (exercise) => Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        '${l10n.workoutExerciseSetsReps(exercise.name, exercise.sets, exercise.reps)} · '
                        '${l10n.restSecondsValue(exercise.restSeconds)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  )
                else if (subtitle.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }),
        if (max != null && max < orderedDays.length)
          Text(
            '${l10n.workoutDaysCount(orderedDays.length - visibleDays.length)} más',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }
}

class _WorkoutDayStartCard extends StatelessWidget {
  const _WorkoutDayStartCard({
    required this.dayLabel,
    required this.subtitle,
    required this.onTap,
  });

  final String dayLabel;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Row(
            children: [
              const Icon(Icons.calendar_today_outlined),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      dayLabel,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthSelector extends StatelessWidget {
  const _MonthSelector({
    required this.months,
    required this.selected,
    required this.onSelected,
  });

  final List<_MonthKey> months;
  final _MonthKey? selected;
  final void Function(_MonthKey) onSelected;

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemBuilder: (context, index) {
          final month = months[index];
          final isSelected = month == selected;

          return ChoiceChip(
            label: Text(month.label),
            selected: isSelected,
            onSelected: (value) {
              if (value) {
                onSelected(month);
              }
            },
          );
        },
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemCount: months.length,
      ),
    );
  }
}

class _RoutineStatusBadge extends StatelessWidget {
  const _RoutineStatusBadge({
    required this.isActive,
    required this.isPaused,
    required this.l10n,
  });

  final bool isActive;
  final bool isPaused;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? Theme.of(context).colorScheme.primaryContainer
        : isPaused
        ? Theme.of(context).colorScheme.tertiaryContainer
        : Theme.of(context).colorScheme.surfaceContainerHighest;
    final label = isActive
        ? l10n.activeStatus
        : isPaused
        ? l10n.pendingStatus
        : l10n.inactiveStatus;
    final textColor = isActive
        ? Theme.of(context).colorScheme.onPrimaryContainer
        : isPaused
        ? Theme.of(context).colorScheme.onTertiaryContainer
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: color,
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _EmptyWorkoutState extends StatelessWidget {
  const _EmptyWorkoutState({
    required this.hasError,
    required this.error,
    required this.onRetry,
    required this.label,
    this.description,
  });

  final bool hasError;
  final String? error;
  final VoidCallback? onRetry;
  final String label;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GymSurface(
      width: double.infinity,
      child: Column(
        children: [
          Icon(
            hasError
                ? Icons.error_outline_rounded
                : Icons.fitness_center_rounded,
            size: 38,
            color: hasError
                ? Theme.of(context).colorScheme.error
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            label,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
            textAlign: TextAlign.center,
          ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.small),
            Text(description!, textAlign: TextAlign.center),
          ],
          if (error != null) ...[
            const SizedBox(height: AppSpacing.small),
            Text(error!, textAlign: TextAlign.center),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.medium),
            ElevatedButton(
              onPressed: onRetry,
              child: Text(AppLocalizations.of(context).exerciseRetry),
            ),
          ],
        ],
      ),
    );
  }
}

String _daySummary(
  workouts_pkg.WorkoutDayPlan plan, {
  required AppLocalizations l10n,
}) {
  final names = plan.exercises
      .take(3)
      .map((exercise) => exercise.name)
      .toList(growable: false);

  final remaining = plan.exercises.length - names.length;
  final suffix = remaining > 0 ? ' +$remaining' : '';
  final list = names.join(', ');

  return '${l10n.routineDayExerciseCount(plan.exercises.length)} · $list$suffix';
}

String _dayLabelFromApiValue(
  String? apiValue, {
  required AppLocalizations l10n,
}) {
  final day = workouts_pkg.WorkoutDay.fromApiValue(apiValue);
  if (day == null) return l10n.dayNotAssigned;

  return switch (day) {
    workouts_pkg.WorkoutDay.monday => l10n.weekdayMonday,
    workouts_pkg.WorkoutDay.tuesday => l10n.weekdayTuesday,
    workouts_pkg.WorkoutDay.wednesday => l10n.weekdayWednesday,
    workouts_pkg.WorkoutDay.thursday => l10n.weekdayThursday,
    workouts_pkg.WorkoutDay.friday => l10n.weekdayFriday,
    workouts_pkg.WorkoutDay.saturday => l10n.weekdaySaturday,
    workouts_pkg.WorkoutDay.sunday => l10n.weekdaySunday,
  };
}

_MonthKey? _resolveSelectedMonthKey({
  required _MonthKey? requestedMonth,
  required List<_MonthKey> availableMonths,
  required _MonthKey fallbackMonth,
}) {
  if (requestedMonth != null && availableMonths.contains(requestedMonth)) {
    return requestedMonth;
  }

  if (availableMonths.contains(fallbackMonth)) {
    return fallbackMonth;
  }

  if (availableMonths.isNotEmpty) {
    return availableMonths.first;
  }

  return null;
}

List<_MonthKey> _orderedMonthKeys(List<_MonthKey> months) {
  final ordered = [...months];
  ordered.sort((left, right) => right.compareTo(left));
  return ordered;
}

String _monthLabel(DateTime? date, {String fallback = 'Sin fecha'}) {
  if (date == null) return fallback;

  final months = const [
    'Enero',
    'Febrero',
    'Marzo',
    'Abril',
    'Mayo',
    'Junio',
    'Julio',
    'Agosto',
    'Septiembre',
    'Octubre',
    'Noviembre',
    'Diciembre',
  ];

  return '${months[date.month - 1]} ${date.year}';
}

class _MonthKey implements Comparable<_MonthKey> {
  const _MonthKey(this.year, this.month, this.label);

  final int year;
  final int month;
  final String label;

  @override
  int compareTo(_MonthKey other) {
    if (year == 0 || other.year == 0) {
      return year == 0 ? (other.year == 0 ? 0 : 1) : -1;
    }

    final yearComparison = other.year.compareTo(year);
    if (yearComparison != 0) return yearComparison;
    return other.month.compareTo(month);
  }

  @override
  bool operator ==(Object other) =>
      other is _MonthKey && other.year == year && other.month == month;

  @override
  int get hashCode => Object.hash(year, month);
}

_MonthKey _toMonthKey(DateTime? date) {
  if (date == null) {
    return const _MonthKey(0, 0, 'Sin fecha');
  }

  return _MonthKey(date.year, date.month, _monthLabel(date));
}

String _normalizedExerciseId(String rawId) => rawId.trim().toLowerCase();

String? _firstNotBlank(List<String?> candidates) {
  for (final candidate in candidates) {
    if (candidate != null && candidate.trim().isNotEmpty) {
      return candidate.trim();
    }
  }
  return null;
}
