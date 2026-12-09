import 'workout_day.dart';
import 'workout_exercise.dart';

class WorkoutDayPlan {
  const WorkoutDayPlan({required this.day, required this.exercises});

  static const int maximumExercises = 30;

  final WorkoutDay day;
  final List<WorkoutExercise> exercises;

  WorkoutDayPlan copyWith({List<WorkoutExercise>? exercises}) =>
      WorkoutDayPlan(day: day, exercises: exercises ?? this.exercises);
}
