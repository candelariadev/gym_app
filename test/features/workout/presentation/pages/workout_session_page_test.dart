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
      expect(store.weightsFor(0).first, isNull);
      expect(find.text('Terminé la serie 1'), findsOneWidget);

      final chainField = _field(0, 'chains');
      await tester.ensureVisible(chainField);
      await tester.enterText(chainField, '99999');
      await tester.pump();
      await tester.tap(find.text('Terminé la serie 1'));
      await tester.pump();
      expect(store.seriesFor(0).first, isFalse);

      await tester.ensureVisible(chainField);
      await tester.enterText(chainField, '7,5');
      await tester.pump();
      expect(store.chainWeightsFor(0).first, 7.5);
      expect(store.seriesFor(0).first, isFalse);

      await tester.tap(find.text('Terminé la serie 1'));
      await tester.pump();
      expect(store.seriesFor(0).first, isTrue);
      expect(store.weightsFor(0).first, 40);
      expect(store.chainWeightsFor(0).first, 7.5);
      expect(store.repetitionsFor(0).first, 8);
      store.skipRest();
    },
  );

  testWidgets(
    'cierra el teclado al tocar fuera o completar la serie y conserva la captura',
    (tester) async {
      final store = WorkoutSessionStore(initialSession: _session());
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

      final weight = _field(0, 'weight');
      final reps = _field(0, 'reps');
      await tester.ensureVisible(weight);
      await tester.enterText(weight, '42,5');
      expect(tester.testTextInput.isVisible, isTrue);
      final label = find.text('Serie 1').first;
      await tester.ensureVisible(label);
      await tester.tap(label);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(store.weightsFor(0).first, 42.5);

      await tester.ensureVisible(reps);
      await tester.enterText(reps, '12');
      expect(tester.testTextInput.isVisible, isTrue);
      final complete = find.byKey(const ValueKey('set-0-done'));
      await tester.ensureVisible(complete);
      await tester.tap(complete);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(store.repetitionsFor(0).first, 12);
      expect(store.seriesFor(0).first, isTrue);
      store.skipRest();
    },
    variant: TargetPlatformVariant(<TargetPlatform>{
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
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

    expect(find.text('Anterior: 22,5 kg × 8'), findsOneWidget);
    expect(store.weightsFor(0).first, isNull);
    await tester.tap(find.text('Terminé la serie 1'));
    await tester.pump();
    expect(store.weightsFor(0).first, 22.5);
    expect(store.repetitionsFor(0).first, 8);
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

    expect(find.byIcon(Icons.circle_outlined), findsNWidgets(3));
    expect(find.text('Arena Norte'), findsOneWidget);
    expect(find.text('Gymzas'), findsNothing);
    expect(find.text('0 de 3 series'), findsOneWidget);

    var finishButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Finalizar'),
    );
    expect(finishButton.onPressed, isNull);

    store.setSeriesRepetitions(0, 0, '10');
    store.toggleSeries(0, 0);
    store.setSeriesRepetitions(0, 1, '8');
    store.toggleSeries(0, 1);
    await tester.pump();

    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
    expect(find.text('2 de 3 series'), findsOneWidget);
    finishButton = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Finalizar'),
    );
    expect(finishButton.onPressed, isNotNull);

    await tester.tap(find.widgetWithText(TextButton, 'Finalizar'));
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

  testWidgets('la barra acompaña el descanso hasta la siguiente serie', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var now = DateTime(2026, 12, 31, 18);
    final store = WorkoutSessionStore(
      initialSession: _session(
        plannedRestSeconds: 90,
        extraExercise: true,
        targets: const [
          WorkoutSetTarget(reps: 8, weightKg: 60),
          WorkoutSetTarget(reps: 8, weightKg: 60),
          WorkoutSetTarget(reps: 6, weightKg: 62.5),
        ],
      ),
      now: () => now,
    );
    addTearDown(store.dispose);
    Future<void> elapse(int seconds) async {
      for (var i = 0; i < seconds; i++) {
        now = now.add(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
      }
    }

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
    expect(
      find.text('Al terminar empieza un descanso de 1:30'),
      findsOneWidget,
    );

    await tester.tap(find.text('Terminé la serie 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    expect(find.text('1:30'), findsOneWidget);
    expect(find.text('Sigue la serie 2'), findsOneWidget);
    expect(find.text('60 kg × 8'), findsOneWidget);

    await tester.tap(find.text('+15 s'));
    await tester.pump();
    expect(find.text('1:45'), findsOneWidget);
    await tester.tap(find.text('−15 s'));
    await elapse(30);
    expect(find.text('1:00'), findsOneWidget);

    await elapse(64);
    expect(find.text('El descanso terminó hace 4 s'), findsOneWidget);
    expect(find.text('A la serie 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Empezar serie 2'));
    await tester.pump();
    expect(find.text('Terminé la serie 2'), findsOneWidget);

    // Terminar el ejercicio abre el siguiente y conserva el descanso.
    await tester.tap(find.text('Terminé la serie 2'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    await tester.tap(find.text('Saltar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    await tester.tap(find.text('Terminé la serie 3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 240));
    expect(store.isExerciseCompleted(0), isTrue);
    expect(store.activeExerciseIndex, 1);
    expect(store.isRestActive, isTrue);
    expect(find.text('Terminados'), findsOneWidget);
    await tester.tap(find.text('Saltar'));
    await tester.pumpAndSettle();

    // Sin valores propuestos pide las repeticiones y no registra la serie.
    await tester.tap(find.text('Terminé la serie 1'));
    await tester.pump();
    expect(store.seriesFor(1).first, isFalse);
    expect(store.isRestActive, isFalse);
    await tester.enterText(_field(0, 'reps'), '10');
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.tap(find.text('Terminé la serie 1'));
    await tester.pump();
    expect(store.isRestActive, isFalse);
    expect(find.text('Finalizar rutina'), findsOneWidget);
  });

  testWidgets('la barra cabe con texto grande en un teléfono pequeño', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final store = WorkoutSessionStore(
      initialSession: _session(
        targets: const [
          WorkoutSetTarget(reps: 8, weightKg: 122.5, chainWeightKg: 10),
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
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Terminé la serie 1'));
    await tester.pump();
    expect(find.text('Saltar'), findsOneWidget);
    expect(tester.takeException(), isNull);
    store.adjustRest(-60);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Empezar serie 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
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

    await tester.tap(find.byTooltip('Pausar sesión'));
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

Finder _field(int set, String metric) => find.descendant(
  of: find.byKey(ValueKey('set-$set-$metric')),
  matching: find.byType(TextField),
);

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
  bool extraExercise = false,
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
      if (extraExercise)
        const WorkoutExercise(
          order: 2,
          exerciseId: 'row',
          name: 'Remo',
          seriesCount: 1,
          repetitionRange: '10 reps',
        ),
    ],
  );
}
