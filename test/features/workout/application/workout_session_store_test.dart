import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/workout/application/workout_session_store.dart';
import 'package:gym_app/features/workout/domain/workout_session_data.dart';
import 'package:gym_app/features/workout/domain/workout_exercise_metadata.dart';

void main() {
  test('preserva peso reps y series al restaurar la misma sesion', () {
    final store = WorkoutSessionStore(initialSession: _session());

    store.setSeriesWeight(0, 0, '82.5');
    store.setSeriesRepetitions(0, 0, '11');
    store.toggleSeries(0, 0);
    store.completeExercise(0);
    store.restoreOrReplaceSession(_session(status: 'PAUSED'));

    expect(store.weightsFor(0), [82.5, null, null]);
    expect(store.repetitionsFor(0), [11, null, null]);
    expect(store.seriesFor(0), [true, false, false]);
    expect(store.isExerciseCompleted(0), isTrue);
    expect(store.session.status, 'PAUSED');

    store.dispose();
  });

  test('limpia el progreso cuando cambia la sesion', () {
    final store = WorkoutSessionStore(initialSession: _session());
    store.setSeriesWeight(0, 0, '50');

    store.restoreOrReplaceSession(_session(sessionId: 'session-2'));

    expect(store.weightsFor(0), [null, null, null]);
    expect(store.repetitionsFor(0), [null, null, null]);
    expect(store.seriesFor(0), [false, false, false]);

    store.dispose();
  });

  test('permite finalizar después de completar al menos una serie', () {
    final store = WorkoutSessionStore(initialSession: _session());

    expect(store.completedSetsCount, 0);
    expect(store.totalSetsCount, 3);
    expect(store.remainingSetsCount, 3);
    expect(store.canFinish, isFalse);

    store.setSeriesRepetitions(0, 0, '10');
    store.toggleSeries(0, 0);
    store.setSeriesRepetitions(0, 1, '8');
    store.toggleSeries(0, 1);

    expect(store.completedSetsCount, 2);
    expect(store.remainingSetsCount, 1);
    expect(store.canFinish, isTrue);
    expect(store.areAllExercisesCompleted, isFalse);
    expect(store.areAllSetsCompleted, isFalse);

    store.dispose();
  });

  test(
    'el resumen solo cuenta repeticiones y volumen de las series marcadas',
    () {
      final store = WorkoutSessionStore(initialSession: _session());
      addTearDown(store.dispose);
      store.setSeriesWeight(0, 0, '22.5');
      store.setSeriesRepetitions(0, 0, '8');
      store.toggleSeries(0, 0);
      store.setSeriesRepetitions(0, 1, '12');
      store.toggleSeries(0, 1);
      store.setSeriesWeight(0, 2, '100');
      store.setSeriesRepetitions(0, 2, '48');

      final summary = store.shareSummary(DateTime.utc(2026, 12, 1));
      expect(summary.completedSets, 2);
      expect(summary.repetitions, 20);
      expect(summary.loadVolumeKg, 180);
      expect(summary.exercises.single.sets, 2);

      store.toggleSeries(0, 2);
      expect(summary.completedSets, 2);
      expect(summary.loadVolumeKg, 180);
    },
  );

  test('quitar las repeticiones devuelve la serie a pendiente', () {
    final store = WorkoutSessionStore(initialSession: _session());
    addTearDown(store.dispose);

    store.setSeriesWeight(0, 0, '25');
    expect(store.toggleSeries(0, 0), isFalse);
    store.setSeriesRepetitions(0, 0, '10');
    expect(store.toggleSeries(0, 0), isTrue);
    store.completeExercise(0);

    store.setSeriesRepetitions(0, 0, '');

    expect(store.seriesFor(0), [false, false, false]);
    expect(store.weightsFor(0).first, 25);
    expect(store.canFinish, isFalse);
    expect(store.isExerciseCompleted(0), isFalse);
    store.setSeriesRepetitions(0, 0, '8');
    expect(store.toggleSeries(0, 0), isTrue);
    expect(store.canFinish, isTrue);
  });

  test('incorpora video tardío sin perder el progreso de la sesión', () {
    final store = WorkoutSessionStore(initialSession: _session());
    store.setSeriesWeight(0, 0, '82.5');
    store.setSeriesRepetitions(0, 0, '11');
    store.toggleSeries(0, 0);

    store.applyExerciseMetadata(const {
      'bench-press': WorkoutExerciseMetadata(
        exerciseId: 'bench-press',
        displayName: 'Press de banca',
        youtubeUrl: 'https://youtu.be/abcdefghijk',
      ),
    });

    final exercise = store.session.exercises.single;
    expect(exercise.name, 'Press de banca');
    expect(exercise.metadata?.youtubeUrl, 'https://youtu.be/abcdefghijk');
    expect(store.weightsFor(0), [82.5, null, null]);
    expect(store.repetitionsFor(0), [11, null, null]);
    expect(store.seriesFor(0), [true, false, false]);

    store.dispose();
  });
}

WorkoutSessionData _session({
  String sessionId = 'session-1',
  String status = 'IN_PROGRESS',
}) {
  return WorkoutSessionData(
    sessionId: sessionId,
    routineName: 'Rutina',
    dayTitle: 'Lunes',
    estimatedDurationMinutes: 30,
    totalSeries: 3,
    status: status,
    exercises: const [
      WorkoutExercise(
        order: 1,
        exerciseId: 'bench-press',
        name: 'Bench press',
        seriesCount: 3,
        repetitionRange: '10 reps',
      ),
    ],
  );
}
