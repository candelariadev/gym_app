import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart'
    show GetExercisesUseCase;
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:intl/intl.dart';
import '../../../l10n/app_localizations.dart';
import '../../workout/application/workout_exercise_metadata_resolver.dart';
import '../../workout/domain/workout_exercise_metadata.dart';
import '../../workout/presentation/widgets/routine_muscle_preview.dart';

class NotificationRoutinePage extends StatefulWidget {
  const NotificationRoutinePage({
    super.key,
    required this.routineId,
    required this.verify,
    required this.canVerify,
    this.getExercisesUseCase,
  });
  static const routeName = '/notification/routine';
  final String routineId;
  final GetConfirmedWorkoutUseCase verify;
  final bool Function() canVerify;
  final GetExercisesUseCase? getExercisesUseCase;
  @override
  State<NotificationRoutinePage> createState() =>
      _NotificationRoutinePageState();
}

class _NotificationRoutinePageState extends State<NotificationRoutinePage> {
  Workout? _routine;
  Map<String, WorkoutExerciseMetadata> _exercises = const {};
  bool _loading = true;
  bool _loadingExercises = false;
  WorkoutExerciseMetadataResolver? _resolver;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _routine = null;
    });
    try {
      if (!widget.canVerify()) return;
      final result = await widget.verify(widget.routineId);
      if (mounted && widget.canVerify()) {
        setState(() => _routine = result);
        unawaited(_loadExercises(result));
      }
    } on Object {
      // Nunca abrir caché desde una referencia push sin comprobar acceso remoto.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadExercises(Workout routine) async {
    final getExercises = widget.getExercisesUseCase;
    if (getExercises == null) return;
    setState(() => _loadingExercises = true);
    // Kept between retries so only the missing exercises are requested again.
    final resolver = _resolver ??= WorkoutExerciseMetadataResolver(
      getExercisesUseCase: getExercises,
    );
    final exercises = await resolver.resolve({
      for (final day in routine.days ?? const <WorkoutDayPlan>[])
        for (final exercise in day.exercises) exercise.exerciseId,
    });
    if (mounted && identical(_routine, routine)) {
      setState(() {
        _exercises = exercises;
        _loadingExercises = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context), r = _routine;
    return Scaffold(
      appBar: AppBar(title: Text(l.routineDetailTitle)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: _loading
              ? GymLoadingStatus(label: l.pushVerifying)
              : r == null
              ? GymActionStatusCard(
                  title: l.routineDetailTitle,
                  status: l.pushAccessUnavailable,
                  warning: true,
                  actionLabel: l.exerciseRetry,
                  onAction: _load,
                )
              : ListView(
                  children: [
                    Text(
                      r.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (widget.getExercisesUseCase != null) ...[
                      const SizedBox(height: AppSpacing.xSmall),
                      RoutineMusclePreview(
                        days: [
                          for (final day in r.days ?? const <WorkoutDayPlan>[])
                            _exercises.nameExercises(day),
                        ],
                        metadata: _exercises,
                        loading: _loadingExercises,
                        onRetry: () => _loadExercises(r),
                      ),
                    ],
                    for (final day in r.days ?? <WorkoutDayPlan>[]) ...[
                      const SizedBox(height: AppSpacing.medium),
                      GymSectionCard(
                        title: DateFormat.EEEE(
                          Localizations.localeOf(context).toLanguageTag(),
                        ).format(DateTime(2024, 1, 1 + day.day.index)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (final exercise in day.exercises)
                              Text(
                                '${_exercises.nameFor(exercise.exerciseId, current: exercise.name)} · ${exercise.sets} × ${WorkoutSetTarget.repetitionRange(exercise.seriesTargets, exercise.reps)}',
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
