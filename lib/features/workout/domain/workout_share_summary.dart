import 'package:gymsas_workouts/gymsas_workouts.dart';

class WorkoutShareSummary {
  const WorkoutShareSummary({
    required this.routineName,
    required this.completedAt,
    required this.duration,
    required this.exercises,
  });

  factory WorkoutShareSummary.fromCompletedSession(
    WorkoutSession session, {
    required String routineName,
    required DateTime completedAt,
    required String Function(String exerciseId) exerciseName,
  }) {
    final duration = session.totalDurationSeconds == null
        ? completedAt.difference(session.startedAt ?? completedAt)
        : Duration(seconds: session.totalDurationSeconds!);
    final exercises = session.exercises.map(
      (exercise) => WorkoutShareExercise.fromSets(
        exerciseName(exercise.exerciseId),
        exercise.sets,
      ),
    );
    return WorkoutShareSummary(
      routineName: routineName,
      completedAt: completedAt,
      duration: duration.isNegative ? Duration.zero : duration,
      exercises: List.unmodifiable(
        exercises.where((exercise) => exercise.sets > 0),
      ),
    );
  }

  final String routineName;
  final DateTime completedAt;
  final Duration duration;
  final List<WorkoutShareExercise> exercises;

  int get completedSets =>
      exercises.fold(0, (total, exercise) => total + exercise.sets);
  int get repetitions =>
      exercises.fold(0, (total, exercise) => total + exercise.repetitions);
  double get loadVolumeKg =>
      exercises.fold(0, (total, exercise) => total + exercise.loadVolumeKg);
}

class WorkoutShareExercise {
  const WorkoutShareExercise({
    required this.name,
    required this.sets,
    required this.repetitions,
    required this.loadVolumeKg,
  });

  factory WorkoutShareExercise.fromSets(
    String name,
    Iterable<WorkoutSet> recorded,
  ) {
    var sets = 0;
    var repetitions = 0;
    var volume = 0.0;
    for (final set in recorded) {
      if (!set.completed) continue;
      sets++;
      final reps = set.reps ?? 0;
      if (reps <= 0) continue;
      repetitions += reps;
      final weight = set.weightKg;
      if (weight != null && weight.isFinite && weight > 0) {
        volume += weight * reps;
      }
    }
    return WorkoutShareExercise(
      name: name,
      sets: sets,
      repetitions: repetitions,
      loadVolumeKg: volume,
    );
  }

  final String name;
  final int sets;
  final int repetitions;
  final double loadVolumeKg;
}
