import '../domain/entities/workout_set_target.dart';

abstract final class WorkoutSetTargetCodec {
  static List<WorkoutSetTarget> read(Object? raw) => raw is List
      ? List<WorkoutSetTarget>.unmodifiable(
          raw.map((item) {
            final target = item as Map;
            return WorkoutSetTarget(
              reps: (target['reps'] as num).toInt(),
              weightKg: (target['weightKg'] as num?)?.toDouble(),
              chainWeightKg: (target['chainWeightKg'] as num?)?.toDouble(),
              waveNumber: (target['waveNumber'] as num?)?.toInt(),
            );
          }),
        )
      : const [];

  static Map<String, Object> write(WorkoutSetTarget target) => {
    'reps': target.reps,
    'weightKg': ?target.weightKg,
    'chainWeightKg': ?target.chainWeightKg,
    'waveNumber': ?target.waveNumber,
  };
}
