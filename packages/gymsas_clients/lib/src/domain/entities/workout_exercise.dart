import 'package:gymsas_workouts/gymsas_workouts.dart'
    show WorkoutSetTarget, WorkoutMethodSetting;

class WorkoutExercise {
  const WorkoutExercise({
    required this.exerciseId,
    this.sets,
    this.reps,
    this.restSeconds,
    this.notes,
    this.trainingMethodId,
    this.seriesTargets = const [],
    this.methodSettings = const [],
  });

  final String exerciseId;
  final int? sets;
  final int? reps;
  final int? restSeconds;
  final String? notes;
  final String? trainingMethodId;
  final List<WorkoutSetTarget> seriesTargets;
  final List<WorkoutMethodSetting> methodSettings;
}
