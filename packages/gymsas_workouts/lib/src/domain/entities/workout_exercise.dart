class WorkoutExercise {
  const WorkoutExercise({
    required this.exerciseId,
    required this.name,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.notes,
    this.trainingMethodId,
  });

  final String exerciseId;
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;
  final String? notes;
  final String? trainingMethodId;

  WorkoutExercise copyWith({
    int? sets,
    int? reps,
    int? restSeconds,
    String? notes,
  }) => WorkoutExercise(
    exerciseId: exerciseId,
    name: name,
    sets: sets ?? this.sets,
    reps: reps ?? this.reps,
    restSeconds: restSeconds ?? this.restSeconds,
    notes: notes ?? this.notes,
    trainingMethodId: trainingMethodId,
  );
}
