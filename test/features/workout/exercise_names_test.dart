import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/advised/presentation/pages/my_progress_page.dart';
import 'package:gym_app/features/coach/presentation/pages/coach_create_routine_page.dart';
import 'package:gym_app/features/notifications/presentation/notification_routine_page.dart';
import 'package:gym_app/features/workout/application/my_workouts_controller.dart';
import 'package:gym_app/features/workout/application/workout_exercise_metadata_resolver.dart';
import 'package:gym_app/features/workout/application/workout_session_store.dart';
import 'package:gym_app/features/workout/domain/workout_exercise_metadata.dart';
import 'package:gym_app/features/workout/presentation/pages/workout_today_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import '../../support/fake_exercise_names.dart';

const _id = 'Bench_Press';
final _exercises = GetExercisesUseCase(FakeExerciseNames(_id));

void main() {
  test('usa catálogo, luego nombre recibido y al final un id legible', () {
    const metadata = {
      'bench_press': WorkoutExerciseMetadata(
        exerciseId: 'bench_press',
        displayName: 'Press de banca',
      ),
    };
    expect(metadata.nameFor(_id, current: _id), 'Press de banca');
    expect(metadata.nameFor('Box_Squat', current: 'Sentadilla'), 'Sentadilla');
    expect(metadata.nameFor('Box_Squat', current: 'Box_Squat'), 'Box Squat');
    expect(metadata.nameFor('3_4_Sit-Up'), '3 4 Sit-Up');
  });

  test('conserva los nombres al recargar las rutinas', () async {
    final controller = _controller();
    for (var i = 0; i < 2; i++) {
      await controller.load();
      await pumpEventQueue();
      final item = controller.workouts.single;
      expect(item.workout.days!.single.exercises.map((e) => e.name), [
        'Press de banca',
        'Box Squat',
      ]);
      expect(
        item.availableDayPlans.single.exercises.first.name,
        'Press de banca',
      );
    }
    controller.dispose();
  });

  testWidgets('la rutina del cliente muestra nombres en tarjeta y detalle', (
    tester,
  ) async {
    final controller = _controller();
    final store = WorkoutSessionStore();
    await tester.pumpWidget(
      _app(WorkoutTodayPage(myWorkoutsController: controller, store: store)),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Press de banca'), findsOneWidget);
    expect(find.textContaining('_'), findsNothing);

    await tester.ensureVisible(find.text('Ver detalle'));
    await tester.tap(find.text('Ver detalle'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Press de banca: 4 × 8'), findsOneWidget);
    expect(find.textContaining('_'), findsNothing);
  });

  testWidgets('la rutina abierta desde una notificación muestra nombres', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        NotificationRoutinePage(
          routineId: 'routine-1',
          verify: GetConfirmedWorkoutUseCase(_Workouts()),
          canVerify: () => true,
          getExercisesUseCase: _exercises,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Press de banca · 4 × 8'), findsOneWidget);
    expect(find.textContaining('_'), findsNothing);
  });

  testWidgets('editar una rutina muestra nombres', (tester) async {
    await tester.pumpWidget(
      _app(
        CoachCreateRoutinePage(
          editing: _workout,
          getExercisesUseCase: _exercises,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Press de banca'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Press de banca'), findsOneWidget);
    expect(find.text(_id), findsNothing);
  });

  testWidgets('progreso nombra ejercicios que solo están en sesiones', (
    tester,
  ) async {
    final controller = _controller(workouts: const []);
    await controller.load();
    await tester.pumpWidget(
      _app(
        MyProgressPage(
          getProgress: GetWorkoutProgress(_Progress()),
          myWorkoutsController: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Press de banca'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Press de banca'), findsWidgets);
    expect(find.text(_id), findsNothing);
  });
}

const _day = WorkoutDayPlan(
  day: WorkoutDay.monday,
  exercises: [
    // The API sends no name, so the repository repeats the id.
    WorkoutExercise(
      exerciseId: _id,
      name: _id,
      sets: 4,
      reps: 8,
      restSeconds: 60,
    ),
    WorkoutExercise(
      exerciseId: 'Box_Squat',
      name: 'Box_Squat',
      sets: 3,
      reps: 10,
      restSeconds: 60,
    ),
  ],
);

final _today = DateTime.now();
final _workout = Workout(
  routineId: 'routine-1',
  userId: 'client-1',
  name: 'Fuerza',
  status: 'ACTIVE',
  startDate: _today,
  durationWeeks: 8,
  days: const [_day],
);

MyWorkoutsController _controller({List<Workout>? workouts}) {
  final repository = _Workouts(workouts);
  return MyWorkoutsController(
    getMyWorkouts: GetMyWorkoutsUseCase(repository),
    getMyWorkoutSessions: GetMyWorkoutSessionsUseCase(repository),
    startWorkoutSession: StartWorkoutSessionUseCase(repository),
    pauseWorkoutSession: PauseWorkoutSessionUseCase(repository),
    finishWorkoutSession: FinishWorkoutSessionUseCase(repository),
    exerciseMetadataResolver: WorkoutExerciseMetadataResolver(
      getExercisesUseCase: _exercises,
    ),
  );
}

Widget _app(Widget home) => MaterialApp(
  locale: const Locale('es'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

class _Workouts implements WorkoutRepository {
  _Workouts([List<Workout>? workouts]) : workouts = workouts ?? [_workout];

  final List<Workout> workouts;

  @override
  Future<List<Workout>> getMyWorkouts({bool? activeOnly}) async => workouts;

  @override
  Future<List<WorkoutSession>> getMyWorkoutSessions({
    bool? activeOnly,
  }) async => [
    WorkoutSession(
      id: 'session-1',
      routineId: 'old-routine',
      userId: 'client-1',
      status: 'COMPLETED',
      completedAt: _today,
      exercises: const [
        WorkoutSessionExercise(
          exerciseId: _id,
          sets: [
            WorkoutSet(setNumber: 1, weightKg: 80, reps: 8, completed: true),
          ],
        ),
      ],
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Progress implements WorkoutProgressQueryPort {
  @override
  Future<WorkoutProgress> getProgress(ProgressRequest request) async =>
      WorkoutProgress(
        from: request.from,
        to: request.to,
        historyMonths: 12,
        points: [
          ProgressPoint(
            date: request.to,
            completedSets: 1,
            repetitions: 8,
            maxWeightKg: 80,
            volumeKg: 640,
            sessions: 1,
            trainingDays: 1,
            unrecordedSessions: 0,
          ),
        ],
      );
}
