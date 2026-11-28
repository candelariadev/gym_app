import 'workout_session_exercise.dart';

class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.routineId,
    required this.userId,
    required this.status,
    this.ownerId,
    this.scheduledDay,
    this.notes,
    this.totalDurationSeconds,
    this.startedAt,
    this.completedAt,
    this.exercises = const [],
  });

  final String id;
  final String? ownerId;
  final String routineId;
  final String? scheduledDay;
  final String userId;
  final String status;
  final String? notes;
  final int? totalDurationSeconds;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final List<WorkoutSessionExercise> exercises;

  bool get isActive => status == 'IN_PROGRESS' || status == 'PAUSED';

  double? get plannedSetCompletion {
    var planned = 0;
    var completed = 0;
    var hasRecordedSets = false;
    for (final exercise in exercises) {
      final target = exercise.plannedSets;
      if (target == null || target <= 0) continue;
      planned += target;

      final completedNumbers = <int>{};
      for (final set in exercise.sets) {
        if (set.setNumber < 1 || set.setNumber > target) continue;
        hasRecordedSets = true;
        if (set.completed) completedNumbers.add(set.setNumber);
      }
      completed += completedNumbers.length;
    }
    return hasRecordedSets ? completed / planned : null;
  }
}
