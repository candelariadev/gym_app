import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/notifications/presentation/notification_routine_page.dart';
import 'package:gym_app/features/workout/application/my_workouts_controller.dart';
import 'package:gym_app/features/workout/application/workout_exercise_metadata_resolver.dart';
import 'package:gym_app/features/workout/application/workout_session_store.dart';
import 'package:gym_app/features/workout/domain/routine_muscle_summary.dart';
import 'package:gym_app/features/workout/domain/workout_exercise_metadata.dart';
import 'package:gym_app/features/workout/presentation/pages/workout_today_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

const _muscles = {
  'bench': ['chest'],
  'row': ['middle back'],
  'pullup': ['Lats'],
  'mystery': <String>[],
};

void main() {
  test('suma series por músculo, agrupa la espalda y separa lo que falta', () {
    final summary = RoutineMuscleSummary.of(_days, {
      for (final MapEntry(:key, :value) in _muscles.entries)
        key: WorkoutExerciseMetadata(exerciseId: key, primaryMuscles: value),
    });
    expect(summary.exercises.keys, [RoutineMuscle.back, RoutineMuscle.chest]);
    expect(summary.setsFor(RoutineMuscle.back), 7);
    expect(summary.setsFor(RoutineMuscle.chest), 4);
    expect(summary.unclassified, 1);
    expect(summary.missing, 0);
    expect(RoutineMuscleSummary.of(_days, const {}).missing, 4);
  });

  test('cada músculo tiene su zona en el cuerpo', () {
    expect(
      RoutineMuscle.values.map((muscle) => muscle.name),
      GymMuscle.values.map((muscle) => muscle.name),
    );
  });

  testWidgets('la notificación muestra el mapa y cambia de músculo', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pumpNotification(tester, _Catalog());
    expect(find.text('Espalda: 7 series'), findsOneWidget);
    expect(find.text('Nombre pullup'), findsOneWidget);
    expect(find.textContaining('1 ejercicio no aparece'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
    expect(find.bySemanticsLabel('Cuerpo de frente'), findsOneWidget);

    await tester.tap(find.text('Pecho'));
    await tester.pump();
    expect(find.text('Pecho: 4 series'), findsOneWidget);
    expect(find.text('4 × 6–8'), findsOneWidget);

    // The back muscle, tapped on the second figure.
    final map = tester.getRect(find.byType(AspectRatio).last);
    await tester.tapAt(
      map.topLeft + Offset(map.width * 62 / 150, map.height * 95 / 306),
    );
    await tester.pump();
    expect(find.text('Espalda: 7 series'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Nombre bench · 4 × 6–8'), 200);
    semantics.dispose();
  });

  testWidgets('sin catálogo conserva los días y permite reintentar', (
    tester,
  ) async {
    final catalog = _Catalog()..offline = true;
    await _pumpNotification(tester, catalog);
    expect(find.textContaining('No se pudieron cargar'), findsOneWidget);
    expect(find.byType(GymMuscleMap), findsNothing);
    expect(find.text('bench · 4 × 6–8'), findsOneWidget);

    catalog.offline = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.byType(GymMuscleMap), findsOneWidget);
  });

  testWidgets('un catálogo sin músculos lo explica y no ofrece reintentar', (
    tester,
  ) async {
    await _pumpNotification(tester, _Catalog()..withMuscles = false);
    expect(find.textContaining('El catálogo no indica'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
    expect(find.byType(GymMuscleMap), findsNothing);
  });

  testWidgets('el detalle del cliente se recupera con la hoja abierta', (
    tester,
  ) async {
    final catalog = _Catalog()..offline = true;
    final repository = _Workouts();
    final controller = MyWorkoutsController(
      getMyWorkouts: GetMyWorkoutsUseCase(repository),
      getMyWorkoutSessions: GetMyWorkoutSessionsUseCase(repository),
      startWorkoutSession: StartWorkoutSessionUseCase(repository),
      pauseWorkoutSession: PauseWorkoutSessionUseCase(repository),
      finishWorkoutSession: FinishWorkoutSessionUseCase(repository),
      exerciseMetadataResolver: WorkoutExerciseMetadataResolver(
        getExercisesUseCase: GetExercisesUseCase(catalog),
      ),
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _app(
        WorkoutTodayPage(
          myWorkoutsController: controller,
          store: WorkoutSessionStore(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Ver detalle'));
    await tester.tap(find.text('Ver detalle'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No se pudieron cargar'), findsOneWidget);

    catalog.offline = false;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Espalda: 7 series'), findsOneWidget);
    expect(find.textContaining('Nombre bench: 4 × 8'), findsOneWidget);
  });

  for (final (name, theme, locale) in [
    ('oscuro', AppTheme.dark(), const Locale('es')),
    ('claro en inglés', AppTheme.light(), const Locale('en')),
  ]) {
    testWidgets('cabe en 320 px con letra al doble, $name', (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpNotification(
        tester,
        _Catalog(),
        theme: theme,
        locale: locale,
        textScale: 2,
      );
      expect(find.byType(GymMuscleMap), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

const _days = [
  WorkoutDayPlan(
    day: WorkoutDay.monday,
    exercises: [
      WorkoutExercise(
        exerciseId: 'bench',
        name: 'bench',
        sets: 4,
        reps: 8,
        restSeconds: 120,
        seriesTargets: [
          WorkoutSetTarget(reps: 8),
          WorkoutSetTarget(reps: 8),
          WorkoutSetTarget(reps: 6),
          WorkoutSetTarget(reps: 6),
        ],
      ),
      WorkoutExercise(
        exerciseId: 'row',
        name: 'row',
        sets: 4,
        reps: 10,
        restSeconds: 90,
      ),
    ],
  ),
  WorkoutDayPlan(
    day: WorkoutDay.thursday,
    exercises: [
      WorkoutExercise(
        exerciseId: 'pullup',
        name: 'pullup',
        sets: 3,
        reps: 8,
        restSeconds: 90,
      ),
      WorkoutExercise(
        exerciseId: 'mystery',
        name: 'mystery',
        sets: 2,
        reps: 12,
        restSeconds: 60,
      ),
    ],
  ),
];

Future<void> _pumpNotification(
  WidgetTester tester,
  _Catalog catalog, {
  ThemeData? theme,
  Locale locale = const Locale('es'),
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    _app(
      NotificationRoutinePage(
        routineId: 'routine-1',
        verify: GetConfirmedWorkoutUseCase(_Workouts()),
        canVerify: () => true,
        getExercisesUseCase: GetExercisesUseCase(catalog),
      ),
      theme: theme,
      locale: locale,
      textScale: textScale,
    ),
  );
  await tester.pumpAndSettle();
}

Widget _app(
  Widget home, {
  ThemeData? theme,
  Locale locale = const Locale('es'),
  double textScale = 1,
}) => MaterialApp(
  theme: theme ?? AppTheme.light(),
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.linear(textScale)),
    child: child!,
  ),
  home: home,
);

class _Workouts implements WorkoutRepository {
  @override
  Future<List<Workout>> getMyWorkouts({bool? activeOnly}) async => [
    Workout(
      routineId: 'routine-1',
      userId: 'client-1',
      name: 'Fuerza',
      status: 'ACTIVE',
      startDate: DateTime.now(),
      durationWeeks: 8,
      days: _days,
    ),
  ];

  @override
  Future<List<WorkoutSession>> getMyWorkoutSessions({bool? activeOnly}) async =>
      const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Catalog implements ExerciseCatalogRepository {
  bool offline = false;
  bool withMuscles = true;

  @override
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request) async {
    if (offline) throw StateError('offline');
    final id = request.search!;
    return ExerciseCatalogPage(
      items: [
        ExerciseCatalogItem(
          id: 'mongo-$id',
          exerciseId: id,
          name: LocalizedValue(en: 'Name $id', es: 'Nombre $id'),
          primaryMuscles: withMuscles ? _muscles[id]! : const [],
          secondaryMuscles: const [],
          instructions: const LocalizedStringList(en: [], es: []),
          images: const [],
        ),
      ],
      page: 0,
      size: request.size,
      total: 1,
      totalPages: 1,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
