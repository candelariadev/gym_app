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
}

Future<void> _openEditor(WidgetTester tester) async {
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
      );
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: CoachCreateRoutinePage(
        getExercisesUseCase: GetExercisesUseCase(_UnusedExerciseCatalog()),
        editing: Workout(
          routineId: 'routine',
          userId: 'user',
          callerId: 'user',
          name: 'Rutina semanal',
          status: 'ACTIVE',
          durationWeeks: 8,
          days: [
            WorkoutDayPlan(
              day: WorkoutDay.monday,
              exercises: List.generate(
                30,
                (index) => exercise(index + 1, notes: 'Notas del lunes'),
              ),
            ),
            WorkoutDayPlan(
              day: WorkoutDay.tuesday,
              exercises: [
                exercise(1, sets: 7, notes: 'Notas del martes'),
                exercise(2),
                exercise(3),
              ],
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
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
