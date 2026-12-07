import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/workout/application/workout_session_store.dart';
import 'package:gym_app/features/workout/domain/workout_session_data.dart';
import 'package:gym_app/features/workout/domain/workout_exercise_metadata.dart';
import 'package:gym_app/features/workout/presentation/pages/workout_session_page.dart';
import 'package:gym_app/l10n/app_localizations.dart';
import 'package:gym_app/core/branding/tenant_branding_controller.dart';
import 'package:gym_app/core/connectivity/internet_availability_controller.dart';
import 'package:gymsas_design_system/gymsas_design_system.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart'
    show WorkoutSet, WorkoutSetTarget, WorkoutMethodSetting;

void main() {
  testWidgets(
    'muestra la pauta guardada aunque el catálogo no esté disponible',
    (tester) async {
      final store = WorkoutSessionStore(
        initialSession: _session(
          methodId: 'rest_pause',
          settings: const [
            WorkoutMethodSetting('blockReps', ['8', '4', '2']),
            WorkoutMethodSetting('intraRest', ['20']),
          ],
        ),
      );
      addTearDown(store.dispose);
      await tester.pumpWidget(
        _TestApp(
          online: false,
          child: WorkoutSessionPage(
            store: store,
            onPauseSession: (_) async => true,
            onFinishSession: (_) async => true,
          ),
        ),
      );
      expect(find.text('Pauta del método'), findsOneWidget);
      expect(find.text('8 · 4 · 2'), findsOneWidget);
      expect(find.text('20 s'), findsOneWidget);
    },
  );

  testWidgets(
    'muestra las ondas y aplica la carga de cadenas sin completar la serie',
    (tester) async {
      final store = WorkoutSessionStore(
        initialSession: _session(
          targets: const [
            WorkoutSetTarget(
              reps: 8,
              weightKg: 40,
              chainWeightKg: 6,
              waveNumber: 1,
            ),
            WorkoutSetTarget(
              reps: 6,
              weightKg: 45,
              chainWeightKg: 6,
              waveNumber: 1,
            ),
            WorkoutSetTarget(
              reps: 8,
              weightKg: 42.5,
              chainWeightKg: 6,
              waveNumber: 2,
            ),
          ],
        ),
      );
      addTearDown(store.dispose);
      await tester.pumpWidget(
        _TestApp(
          online: false,
          child: WorkoutSessionPage(
            store: store,
            onPauseSession: (_) async => true,
            onFinishSession: (_) async => true,
          ),
        ),
      );

      expect(find.text('Onda 1'), findsOneWidget);
      expect(find.text('Onda 2'), findsOneWidget);
      final useTarget = find.text('Usar objetivo').first;
      await tester.ensureVisible(useTarget);
      await tester.tap(useTarget);
      await tester.pump();
      expect(store.weightsFor(0).first, 40);
      expect(store.chainWeightsFor(0).first, 6);
      expect(store.repetitionsFor(0).first, 8);
      expect(store.seriesFor(0).first, isFalse);

      final chainField = find
          .widgetWithText(TextField, 'Peso de cadenas')
          .first;
      await tester.ensureVisible(chainField);
      await tester.enterText(chainField, '7,5');
      await tester.pump();
      expect(store.chainWeightsFor(0).first, 7.5);
      expect(store.weightsFor(0).first, 40);
    },
  );

  testWidgets('copia valores previos y respeta el descanso prescrito', (
    tester,
  ) async {
    final store = WorkoutSessionStore(
      initialSession: _session(
        previousSets: const {
          1: WorkoutSet(setNumber: 1, weightKg: 22.5, reps: 8, completed: true),
        },
        plannedRestSeconds: 90,
      ),
    );
    addTearDown(store.dispose);
    await tester.pumpWidget(
      _TestApp(
        online: false,
        child: WorkoutSessionPage(
          store: store,
          onPauseSession: (_) async => true,
          onFinishSession: (_) async => true,
        ),
      ),
    );

    final usePrevious = find.text('Usar valores anteriores');
    await tester.ensureVisible(usePrevious);
    await tester.tap(usePrevious);
    await tester.pump();
    expect(store.weightsFor(0).first, 22.5);
    expect(store.repetitionsFor(0).first, 8);
    expect(store.seriesFor(0).first, isFalse);
    expect(find.text('22.5'), findsOneWidget);

    final complete = find
        .widgetWithText(GymCompletionToggle, 'Marcar serie como terminada')
        .first;
    await tester.ensureVisible(complete);
    await tester.tap(complete);
    await tester.pump();
    expect(store.seriesFor(0).first, isTrue);
    expect(store.remainingRestSeconds, 90);
    store.skipRest();
  });

  testWidgets('permite finalizar con series pendientes y solicita confirmación', (
    tester,
  ) async {
    final store = WorkoutSessionStore(initialSession: _session());
    addTearDown(store.dispose);
    String? finishedSessionId;

    await tester.pumpWidget(
      _TestApp(
        child: WorkoutSessionPage(
          store: store,
          onPauseSession: (_) async => true,
          onFinishSession: (sessionId) async {
            finishedSessionId = sessionId;
            return true;
          },
        ),
      ),
    );

    expect(find.text('Marcar serie como terminada'), findsNWidgets(3));
    expect(find.text('Arena Norte'), findsOneWidget);
    expect(find.text('Gymzas'), findsNothing);
    expect(
      find.text('Completa al menos una serie para poder finalizar.'),
      findsOneWidget,
    );

    var finishButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Finalizar rutina'),
    );
    expect(finishButton.onPressed, isNull);

    store.setSeriesRepetitions(0, 0, '10');
    store.toggleSeries(0, 0);
    store.setSeriesRepetitions(0, 1, '8');
    store.toggleSeries(0, 1);
    await tester.pump();

    expect(find.text('Serie terminada'), findsNWidgets(2));
    expect(
      find.text('2 de 3 series realizadas. Puedes finalizar o continuar.'),
      findsOneWidget,
    );
    finishButton = tester.widget<ElevatedButton>(
      find.widgetWithText(ElevatedButton, 'Finalizar rutina'),
    );
    expect(finishButton.onPressed, isNotNull);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Finalizar rutina'));
    await tester.pumpAndSettle();
    expect(find.text('¿Finalizar la rutina incompleta?'), findsOneWidget);
    expect(
      find.text(
        'Se guardarán 2 de 3 series como realizadas. Las series pendientes (1) quedarán como no realizadas.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Finalizar de todos modos'));
    await tester.pumpAndSettle();

    expect(finishedSessionId, 'session-1');
    expect(find.text('Resumen del entrenamiento'), findsOneWidget);
    expect(find.text('Arena Norte'), findsOneWidget);
    expect(find.text('by Gymzas'), findsOneWidget);
    expect(find.text('2 series'), findsOneWidget);
    store.skipRest();
  });

  testWidgets('permite pausar desde la sesión sin volver al listado', (
    tester,
  ) async {
    final store = WorkoutSessionStore(initialSession: _session());
    addTearDown(store.dispose);
    String? pausedSessionId;

    await tester.pumpWidget(
      _TestApp(
        child: WorkoutSessionPage(
          store: store,
          onPauseSession: (sessionId) async {
            pausedSessionId = sessionId;
            return true;
          },
          onFinishSession: (_) async => true,
        ),
      ),
    );

    await tester.tap(find.text('Pausar sesión'));
    await tester.pumpAndSettle();

    expect(pausedSessionId, 'session-1');
  });

  testWidgets('muestra el video opcional asignado al ejercicio', (
    tester,
  ) async {
    final store = WorkoutSessionStore(
      initialSession: _session(
        metadata: const WorkoutExerciseMetadata(
          exerciseId: 'bench-press',
          youtubeUrl: 'https://www.youtube.com/watch?v=abcdefghijk',
        ),
      ),
    );
    addTearDown(store.dispose);

    await tester.pumpWidget(
      _TestApp(
        child: WorkoutSessionPage(
          store: store,
          onPauseSession: (_) async => true,
          onFinishSession: (_) async => true,
        ),
      ),
    );

    expect(find.text('Ver video de ejecución'), findsOneWidget);
    final action = tester.widget<InkWell>(
      find.byKey(const ValueKey('exercise-video-bench-press')),
    );
    expect(action.onTap, isNotNull);
    final thumbnail = tester.widget<Image>(
      find.byKey(const ValueKey('exercise-video-thumbnail')),
    );
    expect(
      (thumbnail.image as NetworkImage).url,
      'https://i.ytimg.com/vi/abcdefghijk/hqdefault.jpg',
    );
  });

  testWidgets('oculta completamente el video cuando no hay Internet', (
    tester,
  ) async {
    final store = WorkoutSessionStore(
      initialSession: _session(
        metadata: const WorkoutExerciseMetadata(
          exerciseId: 'bench-press',
          youtubeUrl: 'https://www.youtube.com/watch?v=abcdefghijk',
        ),
      ),
    );
    addTearDown(store.dispose);

    await tester.pumpWidget(
      _TestApp(
        online: false,
        child: WorkoutSessionPage(
          store: store,
          onPauseSession: (_) async => true,
          onFinishSession: (_) async => true,
        ),
      ),
    );

    expect(find.text('Ver video de ejecución'), findsNothing);
    expect(find.text('Detalle del ejercicio'), findsNothing);
    final action = tester.widget<InkWell>(
      find.byKey(const ValueKey('exercise-video-bench-press')),
    );
    expect(action.onTap, isNull);
  });
}

class _TestApp extends StatefulWidget {
  const _TestApp({required this.child, this.online = true});

  final Widget child;
  final bool online;

  @override
  State<_TestApp> createState() => _TestAppState();
}

class _TestAppState extends State<_TestApp> {
  late final ValueNotifier<bool> _availability;

  @override
  void initState() {
    super.initState();
    _availability = ValueNotifier(widget.online);
  }

  @override
  void dispose() {
    _availability.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('es'),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: InternetAvailabilityScope(
        availability: _availability,
        child: TenantBrandingScope(
          branding: TenantBranding(
            brandName: 'Arena Norte',
            palette: TenantBranding.defaults.palette,
            assets: const TenantBrandAssets(),
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

WorkoutSessionData _session({
  WorkoutExerciseMetadata? metadata,
  Map<int, WorkoutSet> previousSets = const {},
  int? plannedRestSeconds,
  List<WorkoutSetTarget> targets = const [],
  String? methodId,
  List<WorkoutMethodSetting> settings = const [],
}) {
  return WorkoutSessionData(
    sessionId: 'session-1',
    routineName: 'Rutina de fuerza',
    dayTitle: 'Lunes',
    estimatedDurationMinutes: 30,
    totalSeries: 3,
    status: 'IN_PROGRESS',
    exercises: [
      WorkoutExercise(
        order: 1,
        exerciseId: 'bench-press',
        name: 'Press de banca',
        seriesCount: 3,
        repetitionRange: '10 reps',
        metadata: metadata,
        previousSets: previousSets,
        plannedRestSeconds: plannedRestSeconds,
        seriesTargets: targets,
        trainingMethodId: methodId,
        methodSettings: settings,
      ),
    ],
  );
}
