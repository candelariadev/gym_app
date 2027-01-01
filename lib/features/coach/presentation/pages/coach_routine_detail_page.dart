import 'package:flutter/material.dart';
import '../../../workout/application/workout_exercise_metadata_resolver.dart';
import '../../../workout/domain/workout_exercise_metadata.dart';
import '../../../workout/presentation/widgets/training_method_caption.dart';
import 'package:gymsas_clients/gymsas_clients.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart'
    show GetExercisesUseCase;
import 'package:gymsas_workouts/gymsas_workouts.dart'
    show WorkoutManagementPort, WorkoutSetTarget;

import '../../../../l10n/app_localizations.dart';
import '../../domain/routine_builder_models.dart';
import '../localization/client_catalog_localizations.dart';
import '../widgets/routine_management_actions.dart';

class CoachRoutineDetailArgs {
  const CoachRoutineDetailArgs({
    required this.workout,
    required this.clientName,
  });

  final AssignedWorkout workout;
  final String clientName;
}

class CoachRoutineDetailPage extends StatefulWidget {
  const CoachRoutineDetailPage({
    super.key,
    this.manageWorkouts,
    this.trainerUserId,
    this.getExercisesUseCase,
  });

  final WorkoutManagementPort? manageWorkouts;
  final String? trainerUserId;
  final GetExercisesUseCase? getExercisesUseCase;

  static const routeName = '/coach/routine-detail';

  @override
  State<CoachRoutineDetailPage> createState() => _CoachRoutineDetailPageState();
}

class _CoachRoutineDetailPageState extends State<CoachRoutineDetailPage> {
  Map<String, WorkoutExerciseMetadata> _exercises = const {};
  AssignedWorkout? _requested;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is CoachRoutineDetailArgs &&
        !identical(args.workout, _requested)) {
      _requested = args.workout;
      _loadExercises(args.workout);
    }
  }

  Future<void> _loadExercises(AssignedWorkout workout) async {
    final getExercises = widget.getExercisesUseCase;
    if (getExercises == null) return;
    final exercises =
        await WorkoutExerciseMetadataResolver(
          getExercisesUseCase: getExercises,
        ).resolve({
          for (final day in workout.days)
            for (final exercise in day.exercises) exercise.exerciseId,
        });
    if (mounted && identical(workout, _requested)) {
      setState(() => _exercises = exercises);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is! CoachRoutineDetailArgs) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.routineDetailTitle)),
        body: Center(child: Text(l10n.routineNotFound)),
      );
    }

    final workout = args.workout;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.routineDetailTitle),
        actions: [
          if (widget.manageWorkouts != null &&
              widget.trainerUserId != null &&
              workout.callerId == widget.trainerUserId)
            RoutineManagementActions(
              workout: managedAssignedWorkout(workout),
              management: widget.manageWorkouts!,
              onChanged: () => Navigator.of(context).pop(true),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _RoutineHeader(workout: workout, clientName: args.clientName),
            const SizedBox(height: AppSpacing.large),
            Text(
              l10n.weeklyPlanTitle,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.weeklyPlanSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.medium),
            for (
              var dayIndex = 0;
              dayIndex < workout.days.length;
              dayIndex++
            ) ...[
              if (dayIndex > 0) const SizedBox(height: AppSpacing.small),
              _RoutineDay(
                day: workout.days[dayIndex],
                initiallyExpanded: dayIndex == 0,
                exercises: _exercises,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RoutineHeader extends StatelessWidget {
  const _RoutineHeader({required this.workout, required this.clientName});

  final AssignedWorkout workout;
  final String clientName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final startDate = workout.startDate;
    final durationWeeks = workout.durationWeeks;
    final metadata = startDate != null && durationWeeks != null
        ? l10n.workoutWeeklyMetadata(
            workout.days.length,
            MaterialLocalizations.of(
              context,
            ).formatCompactDate(startDate.toLocal()),
            workout.totalExercises,
            durationWeeks,
          )
        : l10n.workoutMetadata(
            workout.totalExercises,
            l10n.workoutDaysCount(workout.days.length),
          );

    return GymSurface(
      backgroundColor: theme.colorScheme.primaryContainer,
      elevation: GymSurfaceElevation.none,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                child: const Icon(Icons.fitness_center_rounded),
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.routineAssignedTo(clientName),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
              GymTag(label: l10n.clientStatusLabel(workout.status)),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          Text(
            metadata,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (workout.notes != null && workout.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: AppSpacing.small),
            Text(
              workout.notes!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoutineDay extends StatelessWidget {
  const _RoutineDay({
    required this.day,
    required this.initiallyExpanded,
    required this.exercises,
  });

  final WorkoutDayPlan day;
  final bool initiallyExpanded;
  final Map<String, WorkoutExerciseMetadata> exercises;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return GymWorkoutDayCard(
      title: l10n.workoutDayLabel(day.day),
      subtitle: l10n.routineDayExerciseCount(day.exercises.length),
      initiallyExpanded: initiallyExpanded,
      exercises: day.exercises.indexed
          .map(
            (entry) => GymWorkoutExerciseTile(
              position: entry.$1 + 1,
              title: exercises.nameFor(entry.$2.exerciseId),
              setsLabel: l10n.setsLabel,
              setsValue: entry.$2.sets?.toString() ?? l10n.metricUnavailable,
              repsLabel: l10n.repsLabel,
              repsValue: entry.$2.seriesTargets.isEmpty
                  ? entry.$2.reps?.toString() ?? l10n.metricUnavailable
                  : WorkoutSetTarget.repetitionRange(
                      entry.$2.seriesTargets,
                      entry.$2.reps,
                    ),
              restLabel: l10n.restLabel,
              restValue: entry.$2.restSeconds == null
                  ? l10n.metricUnavailable
                  : l10n.restSecondsValue(entry.$2.restSeconds!),
              notes: entry.$2.notes,
              method: entry.$2.trainingMethodId == null
                  ? null
                  : TrainingMethodCaption(methodId: entry.$2.trainingMethodId!),
            ),
          )
          .toList(growable: false),
    );
  }
}
