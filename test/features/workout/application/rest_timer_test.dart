import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/workout/application/rest_alert.dart';
import 'package:gym_app/features/workout/application/workout_session_store.dart';
import 'package:gym_app/features/workout/domain/workout_session_data.dart';
import 'package:gym_app/features/workout/infrastructure/platform_rest_alert.dart';

final _start = DateTime(2026, 12, 31, 18);

RestAlertCopy _copy(WorkoutSetPosition next) => RestAlertCopy(
  title: 'Fin',
  body: '${next.exercise + 1}.${next.series + 1}',
);

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> run(
    WidgetTester tester,
    Future<void> Function(WorkoutSessionStore store, _Alert alert) body, {
    bool enabled = true,
  }) async {
    final startedAt = tester.binding.clock.now();
    final alert = _Alert(enabled);
    final store = WorkoutSessionStore(
      initialSession: _session,
      restAlert: alert,
      now: () => _start.add(tester.binding.clock.now().difference(startedAt)),
    );
    await tester.pump();
    alert.log.clear();
    await body(store, alert);
    store.dispose();
  }

  testWidgets('programa, cuenta los últimos segundos y avisa una sola vez', (
    tester,
  ) async {
    await run(tester, (store, alert) async {
      store.startRestTimer(seconds: 10, alert: _copy);
      expect(alert.log, ['schedule 10 1.1']);
      await tester.pump(const Duration(seconds: 6));
      expect(store.remainingRestSeconds, 4);
      await tester.pump(const Duration(seconds: 6));
      expect(alert.log.skip(1), ['tick', 'tick', 'tick', 'finished']);
      expect(store.isRestFinished, isTrue);
      expect(store.restOverrunSeconds, 2);
      store.skipRest();
      expect(store.isRestFinished, isFalse);
      expect(alert.log.last, 'cancel');
    });
  });

  testWidgets('saltar cancela el aviso y no suena', (tester) async {
    await run(tester, (store, alert) async {
      store.startRestTimer(seconds: 10, alert: _copy);
      store.skipRest();
      await tester.pump(const Duration(seconds: 20));
      expect(alert.log, ['schedule 10 1.1', 'cancel']);
    });
  });

  testWidgets(
    'ajustar reprograma, y quitar todo el tiempo termina el descanso',
    (tester) async {
      await run(tester, (store, alert) async {
        store.startRestTimer(seconds: 20, alert: _copy);
        store.adjustRest(15);
        expect(store.remainingRestSeconds, 35);
        expect(store.restDurationSeconds, 35);
        store.adjustRest(-15);
        expect(alert.log.last, 'schedule 20 1.1');
        store.adjustRest(-15);
        store.adjustRest(-15);
        expect(store.isRestFinished, isTrue);
        expect(alert.log.last, 'finished');
      });
    },
  );

  testWidgets('abrir otro ejercicio durante el descanso corrige el aviso', (
    tester,
  ) async {
    await run(tester, (store, alert) async {
      store.startRestTimer(seconds: 20, alert: _copy);
      store.focusExercise(1);
      expect(alert.log.last, 'schedule 20 2.1');
    });
  });

  testWidgets('silenciado no programa ni suena, y la elección se guarda', (
    tester,
  ) async {
    await run(tester, (store, alert) async {
      expect(store.restAlertEnabled, isFalse);
      store.startRestTimer(seconds: 5, alert: _copy);
      await tester.pump(const Duration(seconds: 6));
      expect(store.isRestFinished, isTrue);
      expect(alert.log, isEmpty);
      store.setRestAlertEnabled(true);
      expect(alert.log, ['enabled true']);
    }, enabled: false);
  });

  testWidgets('un descanso de cero segundos no inicia la cuenta', (
    tester,
  ) async {
    await run(tester, (store, alert) async {
      store.startRestTimer(seconds: 0, alert: _copy);
      expect(store.isRestActive || store.isRestFinished, isFalse);
      expect(alert.log, isEmpty);
    });
  });

  testWidgets(
    'completar toma los valores propuestos sólo si la serie es válida',
    (tester) async {
      await run(tester, (store, alert) async {
        expect(store.completeSeries(0, 0), isFalse);
        store.setSeriesWeight(0, 0, '40');
        store.setSeriesRepetitions(0, 0, '8');
        expect(store.completeSeries(0, 0), isTrue);
        expect(store.suggestionFor(0, 1), (
          weightKg: 40.0,
          chainWeightKg: null,
          reps: 8,
        ));
        expect(store.completeSeries(0, 1), isTrue);
        expect(store.weightsFor(0)[1], 40);
        expect(store.nextSet, (exercise: 1, series: 0));
      });
    },
  );

  group('adaptador nativo', () {
    const channel = MethodChannel('gymsas/rest_alert');
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        return call.method == 'schedule' ? 'blocked' : null;
      });
    });
    tearDown(() {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    });

    test('informa si las notificaciones están bloqueadas', () async {
      expect(
        await PlatformRestAlert().schedule(
          _start,
          const RestAlertCopy(title: 'a', body: 'b'),
        ),
        RestAlertDelivery.blocked,
      );
      expect(calls.single.arguments, {
        'endsAt': _start.millisecondsSinceEpoch,
        'title': 'a',
        'body': 'b',
      });
    });

    test('a la vista suena, salvo que el final quedara atrás', () async {
      final alert = PlatformRestAlert();
      await alert.restFinished(Duration.zero);
      expect(calls.map((c) => c.method), ['cancel', 'play']);
      calls.clear();
      await alert.restFinished(const Duration(seconds: 30));
      expect(calls.map((c) => c.method), ['cancel']);
    });

    test('en segundo plano deja actuar al aviso del sistema', () async {
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
      final alert = PlatformRestAlert();
      await alert.countdown();
      await alert.restFinished(Duration.zero);
      expect(calls, isEmpty);
      for (final state in [
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
      ]) {
        binding.handleAppLifecycleStateChanged(state);
      }
    });
  });
}

class _Alert implements RestAlert {
  _Alert(this.enabled);
  final bool enabled;
  final log = <String>[];

  @override
  Future<RestAlertDelivery> schedule(
    DateTime endsAt,
    RestAlertCopy copy,
  ) async {
    log.add('schedule ${endsAt.difference(_start).inSeconds} ${copy.body}');
    return RestAlertDelivery.exact;
  }

  @override
  Future<void> cancel() async => log.add('cancel');
  @override
  Future<void> countdown() async => log.add('tick');
  @override
  Future<void> restFinished(Duration late) async => log.add('finished');
  @override
  Future<void> openSettings(RestAlertDelivery delivery) async {}
  @override
  Future<bool> isEnabled() async => enabled;
  @override
  Future<void> setEnabled(bool enabled) async => log.add('enabled $enabled');
}

const _session = WorkoutSessionData(
  sessionId: 's',
  routineName: 'Rutina',
  dayTitle: 'Lunes',
  estimatedDurationMinutes: 30,
  totalSeries: 3,
  status: 'IN_PROGRESS',
  exercises: [
    WorkoutExercise(
      order: 1,
      name: 'Press',
      seriesCount: 2,
      repetitionRange: '8',
    ),
    WorkoutExercise(
      order: 2,
      name: 'Remo',
      seriesCount: 1,
      repetitionRange: '8',
    ),
  ],
);
