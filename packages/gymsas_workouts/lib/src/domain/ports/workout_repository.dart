import '../entities/start_workout_session_command.dart';
import '../entities/assign_workout_command.dart';
import '../entities/workout.dart';
import '../entities/workout_session.dart';
import '../entities/session_performance.dart';

abstract interface class WorkoutRepository {
  Future<Workout> assign(AssignWorkoutCommand command);
  Future<List<Workout>> getMyWorkouts({bool? activeOnly});
  Future<List<WorkoutSession>> getMyWorkoutSessions({bool? activeOnly});
  Future<WorkoutSession> startWorkoutSession(
    StartWorkoutSessionCommand command,
  );
  Future<WorkoutSession> pauseWorkoutSession(String sessionId);
  Future<WorkoutSession> finishWorkoutSession(String sessionId);
}

abstract interface class TimestampedWorkoutSessionPort {
  Future<WorkoutSession> finishWorkoutSessionAt(
    String sessionId,
    DateTime completedAt,
  );
}

abstract interface class WorkoutCheckpointPort {
  Future<String> syncCheckpoint({
    required String operationId,
    required DateTime occurredAt,
    required bool finish,
    required SessionPerformance performance,
    String? sessionId,
    StartWorkoutSessionCommand? start,
  });
}

abstract interface class WorkoutManagementPort {
  Future<Workout> updateWorkout(
    String routineId,
    int? version,
    AssignWorkoutCommand command,
  );
  Future<void> deleteWorkout(String routineId, int? version);
}
