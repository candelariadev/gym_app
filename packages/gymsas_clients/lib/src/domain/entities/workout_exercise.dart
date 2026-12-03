class WorkoutExercise {
  const WorkoutExercise({
    required this.exerciseId,
    this.sets,
    this.reps,
    this.restSeconds,
    this.notes,
    this.trainingMethodId,
  });

  final String exerciseId;
  final int? sets;
  final int? reps;
  final int? restSeconds;
  final String? notes;
  final String? trainingMethodId;
}
