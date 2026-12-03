import 'entities/session_performance.dart';
import 'entities/workout_session.dart';
import 'entities/workout_session_status.dart';

/// Selecciona la última sesión con series válidas de cada ejercicio.
/// El origen es el historial que el repositorio ya filtró por cuenta y plan.
Map<String, Map<int, WorkoutSet>> previousWorkoutSets({
  required WorkoutSession current,
  required Iterable<WorkoutSession> history,
}) {
  if (current.ownerId == null ||
      current.ownerId!.isEmpty ||
      current.userId.isEmpty) {
    return const {};
  }
  final previous = <String, Map<int, WorkoutSet>>{};
  final latest = <String, DateTime>{};
  for (final session in history) {
    final finishedAt = session.completedAt ?? session.startedAt;
    final startedAt = current.startedAt;
    if (session.id == current.id ||
        session.ownerId != current.ownerId ||
        session.userId != current.userId ||
        session.status != WorkoutSessionStatus.completed.value ||
        finishedAt == null ||
        (startedAt != null && finishedAt.isAfter(startedAt))) {
      continue;
    }
    for (final exercise in session.exercises) {
      final id = exercise.exerciseId;
      final previousDate = latest[id];
      if (previousDate != null && !finishedAt.isAfter(previousDate)) continue;
      final sets = <int, WorkoutSet>{};
      for (final set in exercise.sets) {
        final weight = set.weightKg;
        if (set.completed &&
            set.setNumber > 0 &&
            (set.reps ?? 0) > 0 &&
            (weight == null || (weight.isFinite && weight >= 0))) {
          sets[set.setNumber] = set;
        }
      }
      if (sets.isEmpty) continue;
      previous[id] = Map.unmodifiable(sets);
      latest[id] = finishedAt;
    }
  }
  return Map.unmodifiable(previous);
}
