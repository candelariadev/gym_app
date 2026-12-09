import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_create_routine_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

void main() {
  testWidgets('monta solo los ejercicios próximos a la pantalla', (
    tester,
  ) async {
    await _openEditor(tester);

    final mountedFields = find.byType(TextField).evaluate().length;
    expect(mountedFields, lessThan(18));
    expect(find.text('Ejercicio 30'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Ejercicio 30'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Ejercicio 30'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('conserva la edición al reciclar tarjetas y al cambiar de día', (
    tester,
  ) async {
    await _openEditor(tester);
    final notes = find.widgetWithText(TextField, 'Notas (opcional)').first;
    final sets = find.widgetWithText(TextField, 'Series').first;

    await tester.ensureVisible(notes);
    await tester.enterText(notes, '');
    await tester.enterText(sets, '5');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Ejercicio 30'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Ejercicio 1'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Ejercicio 1'),
      -500,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(notes).controller!.text, isEmpty);
    expect(tester.widget<TextField>(sets).controller!.text, '5');

    final tuesday = find.widgetWithText(ChoiceChip, 'Martes');
    await tester.scrollUntilVisible(
      tuesday,
      -300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(tuesday);
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(notes).controller!.text,
      'Notas del martes',
    );
    expect(tester.widget<TextField>(sets).controller!.text, '7');
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'identifica el campo vacío y guarda con un ejercicio sin método',
    (tester) async {
      final workouts = _WorkoutManagement();
      await _openEditor(
        tester,
        manageWorkouts: workouts,
        exerciseCounts: (1, 1),
      );
      final sets = find.widgetWithText(TextField, 'Series').first;
      final save = find.text('Guardar rutina');

      await tester.enterText(sets, '');
      await tester.tap(save);
      await tester.pumpAndSettle();

      expect(workouts.command, isNull);
      expect(find.text('Completa este campo.'), findsOneWidget);
      expect(
        find.text('Lunes · Ejercicio 1. Series debe estar entre 1 y 100.'),
        findsOneWidget,
      );

      await tester.enterText(sets, '4');
      await tester.tap(save);
      await tester.pumpAndSettle();

      final exercise = workouts.command!.days.first.exercises.single;
      expect(exercise.sets, 4);
      expect(exercise.trainingMethodId, isNull);
      expect(exercise.methodSettings, isEmpty);
    },
  );

  testWidgets('indica qué día de la rutina falta completar', (tester) async {
    final workouts = _WorkoutManagement();
    await _openEditor(tester, manageWorkouts: workouts, exerciseCounts: (1, 0));

    await tester.tap(find.text('Guardar rutina'));
    await tester.pumpAndSettle();

    expect(workouts.command, isNull);
    expect(
      find.text('Agrega al menos un ejercicio en Martes.'),
      findsOneWidget,
    );
  });

  testWidgets('un error desconocido se explica sin mostrar su código', (
    tester,
  ) async {
    const error = WorkoutException(
      WorkoutErrorCode.invalidInput,
      'BAD_REQUEST',
    );
    final workouts = _WorkoutManagement(error: error);
    await _openEditor(tester, manageWorkouts: workouts, exerciseCounts: (1, 1));

    await tester.tap(find.text('Guardar rutina'));
    await tester.pumpAndSettle();

    expect(
      find.text('No se pudo guardar la rutina. Intenta de nuevo.'),
      findsOneWidget,
    );
    expect(find.textContaining('BAD_REQUEST'), findsNothing);
  });

  testWidgets('muestra el límite del plan que rechazó la rutina', (
    tester,
  ) async {
    const message = 'Tu plan permite hasta 1 días por semana en cada rutina.';
    final workouts = _WorkoutManagement(
      error: const WorkoutException(WorkoutErrorCode.invalidInput, message),
    );
    await _openEditor(tester, manageWorkouts: workouts);

    await tester.tap(find.text('Guardar rutina'));
    await tester.pumpAndSettle();

    expect(workouts.command, isNotNull);
    expect(
      find.text('Tu plan permite hasta 1 día por semana en cada rutina.'),
      findsOneWidget,
    );
  });
}

Future<void> _openEditor(
  WidgetTester tester, {
  WorkoutManagementPort? manageWorkouts,
  (int, int) exerciseCounts = (30, 3),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(393, 852);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  WorkoutExercise exercise(int index, {int sets = 3, String? notes}) =>
      WorkoutExercise(
        exerciseId: 'exercise-$index',
        name: 'Ejercicio $index',
        sets: sets,
        reps: 10,
        restSeconds: 60,
        notes: notes,
        methodSettings: index == 1
            ? const [
                WorkoutMethodSetting('pumpTarget', ['moderate']),
              ]
            : const [],
      );
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: CoachCreateRoutinePage(
        getExercisesUseCase: GetExercisesUseCase(_UnusedExerciseCatalog()),
        manageWorkouts: manageWorkouts,
        editing: Workout(
          routineId: 'routine',
          userId: 'user',
          callerId: 'user',
          name: 'Rutina semanal',
          status: 'ACTIVE',
          startDate: DateTime(2026, 8, 31),
          durationWeeks: 8,
          days: [
            WorkoutDayPlan(
              day: WorkoutDay.monday,
              exercises: List.generate(
                exerciseCounts.$1,
                (index) => exercise(index + 1, notes: 'Notas del lunes'),
              ),
            ),
            WorkoutDayPlan(
              day: WorkoutDay.tuesday,
              exercises: List.generate(
                exerciseCounts.$2,
                (index) => index == 0
                    ? exercise(1, sets: 7, notes: 'Notas del martes')
                    : exercise(index + 1),
              ),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _WorkoutManagement implements WorkoutManagementPort {
  _WorkoutManagement({this.error});

  final WorkoutException? error;
  AssignWorkoutCommand? command;

  @override
  Future<Workout> updateWorkout(
    String routineId,
    int? version,
    AssignWorkoutCommand command,
  ) async {
    this.command = command;
    if (error case final failure?) throw failure;
    return Workout(
      routineId: routineId,
      userId: command.userId,
      name: command.name,
      status: 'ACTIVE',
    );
  }

  @override
  Future<void> deleteWorkout(String routineId, int? version) {
    throw UnimplementedError();
  }
}

class _UnusedExerciseCatalog implements ExerciseCatalogRepository {
  @override
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request) {
    throw StateError('El editor no debe consultar el catálogo al abrirse.');
  }

  @override
  Future<ExerciseCatalogItem> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
  }) {
    throw UnimplementedError();
  }
}
