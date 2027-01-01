import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_create_routine_page.dart';
import 'package:gym_app/features/coach/presentation/widgets/routine_management_actions.dart';
import 'package:gym_app/features/workout/presentation/widgets/training_method_scope.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

final _routine = _sampleRoutine();

Workout _sampleRoutine({String methodId = 'rest_pause'}) => Workout(
  routineId: 'routine-1',
  userId: 'client',
  callerId: 'coach',
  name: 'Strength',
  status: 'ACTIVE',
  version: 2,
  startDate: DateTime(2025, 1, 6),
  durationWeeks: 6,
  notes: 'Keep original notes',
  days: [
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
          trainingMethodId: methodId,
        ),
        const WorkoutExercise(
          exerciseId: 'press',
          name: 'Press',
          sets: 3,
          reps: 8,
          restSeconds: 60,
        ),
        const WorkoutExercise(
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
  for (final origin in TrainingMethodOrigin.values) {
    testWidgets(
      'carga ascendente dispone de editor especial solo si es global: ${origin.name}',
      (tester) async {
        final method = TrainingMethod(
          id: 'ramping',
          origin: origin,
          nameEs: 'Carga ascendente',
          nameEn: 'Ramping',
          loadFormula: TrainingLoadFormula.linearAscending,
          descriptionEs: 'Sube de peso.',
          descriptionEn: 'Increase the load.',
        );
        await tester.pumpWidget(
          _page(
            _FakeManagement(),
            () {},
            routine: _sampleRoutine(methodId: 'ramping'),
            methods: [method],
          ),
        );
        await tester.tap(find.byTooltip('Editar rutina'));
        await tester.pumpAndSettle();
        final configure = find.widgetWithText(
          FilledButton,
          'Configurar carga ascendente',
        );
        if (origin == TrainingMethodOrigin.base) {
          await tester.scrollUntilVisible(
            configure,
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await Scrollable.ensureVisible(
            tester.element(configure),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tester.tap(configure);
          await tester.pumpAndSettle();
          expect(find.text('Peso inicial'), findsOneWidget);
          expect(find.text('Incremento por serie'), findsOneWidget);
        } else {
          await tester.scrollUntilVisible(
            find.text('Squat'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(configure, findsNothing);
          expect(find.text('Configurar series'), findsNWidgets(2));
        }
      },
    );
  }

  testWidgets('muestra y guarda la pauta específica de bombeo muscular', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final management = _FakeManagement();
    await tester.pumpWidget(
      _page(
        management,
        () {},
        routine: _sampleRoutine(methodId: 'max_pump'),
        methods: const [
          TrainingMethod(
            id: 'max_pump',
            origin: TrainingMethodOrigin.base,
            nameEs: 'Bombeo muscular',
            nameEn: 'Max pump',
            descriptionEs: 'Ajusta las series al bombeo buscado.',
            descriptionEn: 'Adjust sets to the intended pump.',
          ),
        ],
      ),
    );
    await tester.tap(find.byTooltip('Editar rutina'));
    await tester.pumpAndSettle();

    final configure = find.widgetWithText(
      FilledButton,
      'Configurar bombeo muscular',
    );
    await Scrollable.ensureVisible(tester.element(configure), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.tap(configure);
    await tester.pumpAndSettle();

    expect(find.byType(ChoiceChip), findsNWidgets(10));
    final level = find.widgetWithText(ChoiceChip, '8');
    await tester.tap(level);
    await tester.pumpAndSettle();
    expect(tester.widget<ChoiceChip>(level).selected, isTrue);
    final cue = find.widgetWithText(TextFormField, 'Criterio para terminar');
    await Scrollable.ensureVisible(tester.element(cue), alignment: 0.5);
    await tester.pumpAndSettle();
    await tester.enterText(cue, 'Terminar al alcanzar el objetivo pautado.');
    await tester.tap(find.text('Aplicar series'));
    await tester.pumpAndSettle();

    expect(find.text('Bombeo objetivo 8/10'), findsOneWidget);
    await tester.tap(find.text('Guardar rutina'));
    await tester.pumpAndSettle();
    final settings =
        management.updated!.$3.days.single.exercises.first.methodSettings;
    expect(
      {for (final setting in settings) setting.key: setting.values},
      {
        'pumpTarget': ['8'],
        'stopCue': ['Terminar al alcanzar el objetivo pautado.'],
      },
    );
  });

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

Widget _page(
  WorkoutManagementPort management,
  VoidCallback onChanged, {
  Workout? routine,
  List<TrainingMethod> methods = const [],
}) {
  final workout = routine ?? _routine;
  return MaterialApp(
    locale: const Locale('es'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    builder: (_, child) => methods.isEmpty
        ? child!
        : TrainingMethodScope(load: () async => methods, child: child!),
    home: Scaffold(
      body: RoutineManagementActions(
        workout: workout,
        management: management,
        onChanged: onChanged,
      ),
    ),
    onGenerateRoute: (settings) {
      expect(settings.name, CoachCreateRoutinePage.routeName);
      expect(settings.arguments, same(workout));
      return MaterialPageRoute<bool>(
        builder: (_) => CoachCreateRoutinePage(
          editing: workout,
          manageWorkouts: management,
          getExercisesUseCase: const GetExercisesUseCase(_UnusedCatalog()),
        ),
      );
    },
  );
}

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
