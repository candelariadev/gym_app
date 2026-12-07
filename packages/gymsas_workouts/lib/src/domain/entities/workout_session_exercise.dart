import 'workout_method_setting.dart';
import 'workout_set_target.dart';

import 'session_performance.dart';

class WorkoutSessionExercise {
  const WorkoutSessionExercise({
    required this.exerciseId,
    this.plannedSets,
    this.plannedReps,
    this.plannedRestSeconds,
    this.trainingMethodId,
    this.seriesTargets = const [],
    this.methodSettings = const [],
    this.sets = const [],
    this.isCompleted = false,
  });

  final String exerciseId;
  final int? plannedSets;
  final int? plannedReps;
  final int? plannedRestSeconds;
  final String? trainingMethodId;
  final List<WorkoutSetTarget> seriesTargets;
  final List<WorkoutMethodSetting> methodSettings;
  final List<WorkoutSet> sets;
  final bool isCompleted;
}
