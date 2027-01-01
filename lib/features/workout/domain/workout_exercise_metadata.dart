import 'package:gymsas_workouts/gymsas_workouts.dart' show WorkoutDayPlan;

class WorkoutExerciseMetadata {
  const WorkoutExerciseMetadata({
    required this.exerciseId,
    this.displayName,
    this.notes,
    this.imageUrls = const [],
    this.youtubeUrl,
    this.force,
    this.level,
    this.mechanic,
    this.equipment,
    this.category,
    this.primaryMuscles = const [],
    this.secondaryMuscles = const [],
    this.instructions = const [],
  });

  final String exerciseId;
  final String? displayName;
  final String? notes;
  final List<String> imageUrls;

  String? get imageUrl => imageUrls.isEmpty ? null : imageUrls.first;
  final String? youtubeUrl;
  final String? force;
  final String? level;
  final String? mechanic;
  final String? equipment;
  final String? category;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> instructions;
}

/// Workouts only carry the exercise id; names live in the catalog.
/// Used while the catalog is loading, offline, or missing the exercise.
String readableExerciseId(String exerciseId) =>
    exerciseId.trim().replaceAll(RegExp('_+'), ' ');

extension WorkoutExerciseNames on Map<String, WorkoutExerciseMetadata> {
  String nameFor(String exerciseId, {String? current}) {
    final id = exerciseId.trim();
    final catalogName = this[id.toLowerCase()]?.displayName?.trim() ?? '';
    if (catalogName.isNotEmpty) return catalogName;
    final known = current?.trim() ?? '';
    return known.isEmpty || known == id ? readableExerciseId(id) : known;
  }

  WorkoutDayPlan nameExercises(WorkoutDayPlan plan) => plan.copyWith(
    exercises: [
      for (final exercise in plan.exercises)
        exercise.copyWith(
          name: nameFor(exercise.exerciseId, current: exercise.name),
        ),
    ],
  );
}
