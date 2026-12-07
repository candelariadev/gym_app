/// Prescribed load. The chain value is the total added by the chain setup.
class WorkoutSetTarget {
  const WorkoutSetTarget({
    required this.reps,
    this.weightKg,
    this.chainWeightKg,
    this.waveNumber,
  });

  final int reps;
  final double? weightKg;
  final double? chainWeightKg;
  final int? waveNumber;

  static String repetitionRange(List<WorkoutSetTarget> targets, int? fallback) {
    if (targets.isEmpty) return fallback?.toString() ?? '';
    var minimum = targets.first.reps;
    var maximum = minimum;
    for (final target in targets.skip(1)) {
      if (target.reps < minimum) minimum = target.reps;
      if (target.reps > maximum) maximum = target.reps;
    }
    return minimum == maximum ? '$minimum' : '$minimum–$maximum';
  }
}
