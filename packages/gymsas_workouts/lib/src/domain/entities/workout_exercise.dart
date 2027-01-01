import 'workout_method_setting.dart';
import 'workout_set_target.dart';

class WorkoutExercise {
  const WorkoutExercise({
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.notes,
    this.trainingMethodId,
    this.seriesTargets = const [],
    this.methodSettings = const [],
  });

  final String exerciseId;
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;
  final String? notes;
  final String? trainingMethodId;
  final List<WorkoutSetTarget> seriesTargets;
  final List<WorkoutMethodSetting> methodSettings;

  WorkoutExercise copyWith({
    String? name,
    int? sets,
    int? reps,
    int? restSeconds,
    String? notes,
  }) => WorkoutExercise(
    exerciseId: exerciseId,
    name: name ?? this.name,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    restSeconds: restSeconds ?? this.restSeconds,
    notes: notes ?? this.notes,
    trainingMethodId: trainingMethodId,
    seriesTargets: seriesTargets,
    methodSettings: methodSettings,
  );
}
