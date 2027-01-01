import 'package:gymsas_workouts/gymsas_workouts.dart';

import 'workout_exercise_metadata.dart';

enum RoutineMuscle {
  back({'lats', 'middle back', 'lower back'}),
  quads({'quadriceps'}),
  shoulders({'shoulders'}),
  chest({'chest'}),
  hamstrings({'hamstrings'}),
  glutes({'glutes'}),
  calves({'calves'}),
  triceps({'triceps'}),
  biceps({'biceps'}),
  abs({'abdominals'}),
  traps({'traps'}),
  forearms({'forearms'}),
  adductors({'adductors'}),
  abductors({'abductors'}),
  neck({'neck'});

  const RoutineMuscle(this.catalogValues);

  final Set<String> catalogValues;

  static RoutineMuscle? fromCatalog(String value) {
    final key = value.trim().toLowerCase();
    for (final muscle in values) {
      if (muscle.catalogValues.contains(key)) return muscle;
    }
    return null;
  }
}

typedef RoutineMuscleExercise = ({WorkoutDay day, WorkoutExercise exercise});

/// Weekly prescribed sets by primary muscle. It is a plain count, without the
/// secondary muscle weighting the backend applies to the weekly volume.
class RoutineMuscleSummary {
  const RoutineMuscleSummary._({
    required this.exercises,
    required this.unclassified,
    required this.missing,
  });

  factory RoutineMuscleSummary.of(
    List<WorkoutDayPlan> days,
    Map<String, WorkoutExerciseMetadata> metadata,
  ) {
    final found = <RoutineMuscle, List<RoutineMuscleExercise>>{};
    final unclassified = <String>{};
    final missing = <String>{};
    final week = [...days]..sort((a, b) => a.day.index - b.day.index);
    for (final plan in week) {
      for (final exercise in plan.exercises) {
        final id = exercise.exerciseId.trim().toLowerCase();
        final data = metadata[id];
        final muscles = {
          for (final value in data?.primaryMuscles ?? const <String>[])
            ?RoutineMuscle.fromCatalog(value),
        };
        if (muscles.isEmpty) (data == null ? missing : unclassified).add(id);
        for (final muscle in muscles) {
          (found[muscle] ??= []).add((day: plan.day, exercise: exercise));
        }
      }
    }
    int total(RoutineMuscle muscle) => _sets(found[muscle]!);
    final order = found.keys.toList()
      ..sort((a, b) {
        final bySets = total(b).compareTo(total(a));
        return bySets != 0 ? bySets : a.index.compareTo(b.index);
      });
    return RoutineMuscleSummary._(
      exercises: {for (final muscle in order) muscle: found[muscle]!},
      unclassified: unclassified.length,
      missing: missing.length,
    );
  }

  /// Ordered from most to fewest sets.
  final Map<RoutineMuscle, List<RoutineMuscleExercise>> exercises;

  /// Exercises the catalog returned without a known muscle.
  final int unclassified;

  /// Exercises the catalog did not return, for example offline.
  final int missing;

  int setsFor(RoutineMuscle muscle) => _sets(exercises[muscle] ?? const []);

  static int _sets(List<RoutineMuscleExercise> items) =>
      items.fold(0, (total, item) => total + item.exercise.sets);
}
