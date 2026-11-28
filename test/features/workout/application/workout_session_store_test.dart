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
