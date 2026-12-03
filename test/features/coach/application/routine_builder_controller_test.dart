import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/application/routine_builder_controller.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';

void main() {
  test('agrega varios ejercicios al día con una sola actualización', () {
    final controller = RoutineBuilderController();
    var notifications = 0;
    controller.addListener(() => notifications++);

    final added = controller.addExercisesFromCatalog([
      _exerciseItem('bench-press', 'Press de banca'),
      _exerciseItem('squat', 'Sentadilla'),
      _exerciseItem('bench-press', 'Press duplicado'),
    ], 'es');

    expect(added, 2);
    expect(controller.selectedDay.exercises.length, 2);
    expect(controller.selectedDay.exercises.map((item) => item.exerciseId), [
      'bench-press',
      'squat',
    ]);
    expect(notifications, 1);
  });

  test('ignora ejercicios que ya existen en el día', () {
    final controller = RoutineBuilderController();
    final exercise = _exerciseItem('bench-press', 'Press de banca');

    expect(controller.addExercisesFromCatalog([exercise], 'es'), 1);
    expect(controller.addExercisesFromCatalog([exercise], 'es'), 0);
    expect(controller.selectedDay.exercises.length, 1);
  });
}

ExerciseCatalogItem _exerciseItem(String exerciseId, String name) =>
    ExerciseCatalogItem(
      id: exerciseId,
      exerciseId: exerciseId,
      name: LocalizedValue(en: name, es: name),
      primaryMuscles: const ['chest'],
      secondaryMuscles: const [],
      instructions: const LocalizedStringList(en: [], es: []),
      images: const [],
    );
