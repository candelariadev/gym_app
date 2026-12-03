import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_create_routine_page.dart';
import 'package:gym_app/features/coach/presentation/widgets/routine_management_actions.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

final _routine = Workout(
  routineId: 'routine-1',
  userId: 'client',
  callerId: 'coach',
  name: 'Strength',
  status: 'ACTIVE',
  version: 2,
  startDate: DateTime(2025, 1, 6),
  durationWeeks: 6,
  notes: 'Keep original notes',
  days: const [
    WorkoutDayPlan(
      day: WorkoutDay.monday,
      exercises: [
        WorkoutExercise(
          exerciseId: 'squat',
          name: 'Squat',
          sets: 4,
          reps: 8,
          restSeconds: 60,
          notes: 'Controlled tempo',
          trainingMethodId: 'rest_pause',
        ),
        WorkoutExercise(
          exerciseId: 'press',
          name: 'Press',
          sets: 3,
          reps: 8,
          restSeconds: 60,
        ),
        WorkoutExercise(
          exerciseId: 'plank',
          name: 'Plank',
          sets: 3,
          reps: 8,
          restSeconds: 60,
        ),
      ],
    ),
  ],
);

void main() {
  testWidgets('deletes the selected version only after confirmation', (
    tester,
  ) async {
    final management = _FakeManagement();
    var changes = 0;
    await tester.pumpWidget(_page(management, () => changes++));
    await tester.tap(find.byTooltip('Eliminar rutina'));
    await tester.pumpAndSettle();
    final dialog = find.byType(AlertDialog);
    expect(dialog, findsOneWidget);
    expect(
      find.textContaining('Las sesiones registradas se conservarán.'),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: dialog, matching: find.byType(TextButton)),
    );
    await tester.pumpAndSettle();
    expect(management.deleted, isNull);
    expect(changes, 0);

    await tester.tap(find.byTooltip('Eliminar rutina'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: dialog, matching: find.byType(FilledButton)),
    );
    await tester.pumpAndSettle();
    expect(management.deleted, ('routine-1', 2));
    expect(changes, 1);
  });

  testWidgets(
    'edits the original workout and keeps its prescription and notes',
    (tester) async {
      final management = _FakeManagement();
      var changes = 0;
      await tester.pumpWidget(_page(management, () => changes++));
      await tester.tap(find.byTooltip('Editar rutina'));
      await tester.pumpAndSettle();
      expect(find.text('Strength'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Updated strength');
      await tester.tap(find.text('Guardar rutina'));
      await tester.pumpAndSettle();

      final (id, version, command) = management.updated!;
      expect(id, 'routine-1');
      expect(version, 2);
      expect(command.name, 'Updated strength');
      expect(command.startDate, _routine.startDate);
      expect(command.durationWeeks, 6);
      expect(command.notes, 'Keep original notes');
      final exercise = command.days.single.exercises.first;
      expect((exercise.sets, exercise.reps, exercise.restSeconds), (4, 8, 60));
      expect(exercise.notes, 'Controlled tempo');
      expect(exercise.trainingMethodId, 'rest_pause');
      expect(changes, 1);
    },
  );
}

Widget _page(WorkoutManagementPort management, VoidCallback onChanged) =>
    MaterialApp(
      locale: const Locale('es'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: Scaffold(
        body: RoutineManagementActions(
          workout: _routine,
          management: management,
          onChanged: onChanged,
        ),
      ),
      onGenerateRoute: (settings) {
        expect(settings.name, CoachCreateRoutinePage.routeName);
        expect(settings.arguments, same(_routine));
        return MaterialPageRoute<bool>(
          builder: (_) => CoachCreateRoutinePage(
            editing: _routine,
            manageWorkouts: management,
            getExercisesUseCase: const GetExercisesUseCase(_UnusedCatalog()),
          ),
        );
      },
    );

class _FakeManagement implements WorkoutManagementPort {
  (String, int?)? deleted;
  (String, int?, AssignWorkoutCommand)? updated;

  @override
  Future<void> deleteWorkout(String routineId, int? version) async {
    deleted = (routineId, version);
  }

  @override
  Future<Workout> updateWorkout(
    String routineId,
    int? version,
    AssignWorkoutCommand command,
  ) async {
    updated = (routineId, version, command);
    return _routine;
  }
}

class _UnusedCatalog implements ExerciseCatalogRepository {
  const _UnusedCatalog();

  @override
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request) =>
      throw UnimplementedError();

  @override
  Future<ExerciseCatalogItem> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
  }) => throw UnimplementedError();
}
