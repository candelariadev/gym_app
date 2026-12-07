import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/advised/presentation/controllers/my_progress_controller.dart';
import 'package:gym_app/features/advised/presentation/pages/my_progress_page.dart';
import 'package:gym_app/features/workout/application/workout_session_store.dart';
import 'package:gym_app/features/workout/domain/workout_session_data.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart' hide WorkoutExercise;
import 'package:gymsas_workouts/src/infrastructure/repositories/workout_progress_repository.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';

void main() {
  testWidgets('progress fits a small phone with larger text', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: const TextScaler.linear(1.6)),
          child: child!,
        ),
        home: MyProgressPage(getProgress: GetWorkoutProgress(_QueryPort())),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.date_range_outlined));
    await tester.pumpAndSettle();
    expect(find.byType(DateRangePickerDialog), findsOneWidget);
  });

  testWidgets('the progress summary grows past the original metric height', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 750);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: RoleDashboardTemplate(
          appTitle: 'Gymzas',
          logoutTooltip: 'Salir',
          greeting: 'Hola',
          roleLabel: 'Cliente',
          headline: 'Tus entrenamientos',
          quickActionsTitle: 'Acciones',
          metrics: const [
            MetricCard(
              label: 'Series completadas de la última sesión',
              value: 'Sin datos',
              icon: Icons.trending_up_rounded,
              color: Colors.green,
            ),
            MetricCard(
              label: 'Entrenamientos',
              value: '0',
              icon: Icons.calendar_today,
              color: Colors.blue,
            ),
          ],
          content: const [],
          onLogout: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Series completadas de la última sesión'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test(
    'set completion includes skipped exercises and counts each set once',
    () {
      const session = WorkoutSession(
        id: 'session',
        routineId: 'routine',
        userId: 'user',
        status: 'COMPLETED',
        exercises: [
          WorkoutSessionExercise(
            exerciseId: 'squat',
            plannedSets: 2,
            sets: [
              WorkoutSet(setNumber: 1, reps: 10, completed: true),
              WorkoutSet(setNumber: 1, reps: 10, completed: true),
              WorkoutSet(setNumber: 2, completed: false),
              WorkoutSet(setNumber: 3, reps: 10, completed: true),
            ],
          ),
          WorkoutSessionExercise(exerciseId: 'press', plannedSets: 2),
        ],
      );

      expect(session.plannedSetCompletion, 0.25);
    },
  );

  testWidgets('shows session frequency for legacy workouts without series', (
    tester,
  ) async {
    final port = _QueryPort()..legacySession = true;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('es'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light(),
        home: MyProgressPage(getProgress: GetWorkoutProgress(port)),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<GymProgressChart>(
      find.byType(GymProgressChart),
    );
    expect(chart.title, 'Sesiones');
    expect(chart.points.single.value, 1);
    final metric = tester.widget<DropdownButtonFormField<ProgressMetric>>(
      find.byType(DropdownButtonFormField<ProgressMetric>),
    );
    expect(metric.initialValue, ProgressMetric.sessions);
  });

  test('restores recorded sets and persists completed performance', () async {
    final port = _PerformancePort();
    final store = WorkoutSessionStore(
      recordPerformance: RecordWorkoutPerformance(port),
      initialSession: const WorkoutSessionData(
        sessionId: 's',
        status: 'IN_PROGRESS',
        routineName: 'Routine',
        dayTitle: null,
        estimatedDurationMinutes: 20,
        totalSeries: 1,
        exercises: [
          WorkoutExercise(
            order: 1,
            name: 'Squat',
            exerciseId: 'squat',
            seriesCount: 1,
            repetitionRange: '10',
            recordedSets: [
              WorkoutSet(setNumber: 1, weightKg: 20, reps: 10, completed: true),
            ],
          ),
        ],
      ),
    );
    addTearDown(store.dispose);
    expect(store.weightsFor(0), [20]);
    expect(store.repetitionsFor(0), [10]);
    expect(store.areAllExercisesCompleted, isTrue);
    store.setSeriesWeight(0, 0, '22.5');
    await store.flushPerformance();
    expect(port.saved!.exercises.single.sets.single.weightKg, 22.5);
    expect(port.saved!.exercises.single.sets.single.completed, isTrue);
    store.toggleSeries(0, 0);
    expect(store.areAllExercisesCompleted, isFalse);
  });

  test('failed persistence remains visible and is retryable', () async {
    final port = _PerformancePort()..fail = true;
    final store = WorkoutSessionStore(
      recordPerformance: RecordWorkoutPerformance(port),
      initialSession: const WorkoutSessionData(
        sessionId: 's',
        status: 'IN_PROGRESS',
        routineName: 'R',
        dayTitle: null,
        estimatedDurationMinutes: 1,
        totalSeries: 1,
        exercises: [
          WorkoutExercise(
            order: 1,
            name: 'Squat',
            exerciseId: 'squat',
            seriesCount: 1,
            repetitionRange: '10',
          ),
        ],
      ),
    );
    addTearDown(store.dispose);
    await expectLater(
      store.flushPerformance(),
      throwsA(isA<ProgressException>()),
    );
    expect(store.saveFailed, isTrue);
    port.fail = false;
    await store.flushPerformance();
    expect(store.saveFailed, isFalse);
  });

  test(
    'GraphQL query forwards window and uses nullable measured load',
    () async {
      final client = _GraphQlClient();
      final repository = GraphQlWorkoutProgressRepository(
        client,
        () => 'test-token',
      );
      final progress = await repository.getProgress(
        ProgressRequest(
          from: DateTime(2026, 10, 1),
          to: DateTime(2026, 10, 20),
          granularity: ProgressGranularity.week,
          timeZone: '-06:00',
        ),
      );
      expect(client.variables['granularity'], 'WEEK');
      expect(client.variables['timeZone'], '-06:00');
      expect(progress.historyMonths, 1);
      expect(progress.points.single.maxWeightKg, isNull);
    },
  );

  test(
    'GraphQL checkpoint sends the start, series and status in one call',
    () async {
      final client = _GraphQlClient();
      final repository = GraphQlWorkoutProgressRepository(
        client,
        () => 'test-token',
      );
      final id = await repository.syncCheckpoint(
        operationId: 'checkpoint',
        occurredAt: DateTime.utc(2026, 10, 20, 9),
        finish: true,
        start: StartWorkoutSessionCommand(
          routineId: 'routine',
          scheduledDay: 'MONDAY',
          clientRequestId: 'start-key',
          startedAt: DateTime.utc(2026, 10, 20, 8),
        ),
        performance: const SessionPerformance(
          sessionId: 'local',
          exercises: [
            ExercisePerformance(
              exerciseId: 'squat',
              sets: [
                WorkoutSet(setNumber: 1, reps: 8, completed: true),
                WorkoutSet(setNumber: 2, completed: false),
              ],
            ),
          ],
        ),
      );
      expect(id, 'server-session');
      expect(client.calls, 1);
      final input = client.variables['input'] as Map;
      expect(input['operationId'], 'checkpoint');
      expect(input['finish'], isTrue);
      expect(input.containsKey('sessionId'), isFalse);
      expect(input['start']['clientRequestId'], 'start-key');
      expect(
        input['performance']['exercises'][0]['sets'][1]['completed'],
        isFalse,
      );
    },
  );

  testWidgets(
    'shows subscription window, chart and daily weekly monthly controls',
    (tester) async {
      final port = _QueryPort();
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          home: MyProgressPage(getProgress: GetWorkoutProgress(port)),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(GymProgressChart), findsOneWidget);
      expect(find.text('Diario'), findsOneWidget);
      expect(find.text('Semanal'), findsOneWidget);
      expect(find.text('Mensual'), findsOneWidget);
      await tester.tap(find.text('Mensual'));
      await tester.pumpAndSettle();
      expect(port.lastRequest!.granularity, ProgressGranularity.month);
      port.fail = true;
      await tester.tap(find.text('Semanal'));
      await tester.pumpAndSettle();
      expect(
        find.text('Tu suscripción no permite consultar este periodo.'),
        findsOneWidget,
      );
      expect(find.byType(GymProgressChart), findsNothing);
    },
  );

  test('progress controller forwards the selected exercise', () async {
    final port = _QueryPort();
    final controller = MyProgressController(GetWorkoutProgress(port));
    addTearDown(controller.dispose);
    await controller.selectExercise('squat');
    expect(port.lastRequest?.exerciseId, 'squat');
    await controller.selectExercise('');
    expect(port.lastRequest?.exerciseId, isNull);
  });
}

class _PerformancePort implements SessionPerformanceCommandPort {
  SessionPerformance? saved;
  bool fail = false;
  @override
  Future<void> recordPerformance(SessionPerformance performance) async {
    if (fail) throw const ProgressException(ProgressError.unavailable);
    saved = performance;
  }
}

class _QueryPort implements WorkoutProgressQueryPort {
  ProgressRequest? lastRequest;
  bool fail = false;
  bool legacySession = false;
  @override
  Future<WorkoutProgress> getProgress(ProgressRequest request) async {
    lastRequest = request;
    if (fail) throw const ProgressException(ProgressError.historyNotAllowed);
    return WorkoutProgress(
      from: request.from,
      to: request.to,
      historyMonths: 1,
      earliestDate: request.from,
      points: [
        ProgressPoint(
          date: request.to,
          completedSets: legacySession ? 0 : 3,
          repetitions: legacySession ? 0 : 30,
          maxWeightKg: legacySession ? null : 20,
          volumeKg: legacySession ? 0 : 600,
          sessions: 1,
          trainingDays: 1,
          unrecordedSessions: legacySession ? 1 : 0,
        ),
      ],
    );
  }
}

class _GraphQlClient implements GraphQlClient {
  Map<String, dynamic> variables = {};
  int calls = 0;
  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    this.variables = variables;
    calls++;
    expect(accessToken, 'test-token');
    if (document.contains('mutation SyncWorkoutCheckpoint')) {
      return {
        'syncWorkoutCheckpoint': {
          'id': 'server-session',
          'status': 'COMPLETED',
        },
      };
    }
    return {
      'myWorkoutProgress': {
        'from': '2026-10-01',
        'to': '2026-10-20',
        'earliestDate': '2026-09-20',
        'historyMonths': 1,
        'points': [
          {
            'date': '2026-10-19',
            'completedSets': 2,
            'repetitions': 20,
            'maxWeightKg': null,
            'volumeKg': 0,
            'sessions': 1,
            'trainingDays': 1,
            'unrecordedSessions': 0,
          },
        ],
      },
    };
  }

  @override
  void close() {}
}
