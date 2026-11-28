import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:test/test.dart';

void main() {
  test('selecciona la última sesión válida de la cuenta por ejercicio', () {
    final previous = previousWorkoutSets(
      current: _session('current', day: 10, status: 'IN_PROGRESS'),
      history: [
        _session('first', day: 1, weight: 25),
        _session('other-tenant', day: 9, ownerId: 'other'),
        _session('other-user', day: 9, userId: 'other'),
        _session('unfinished', day: 9, status: 'PAUSED'),
        _session('later', day: 11),
        _session('latest', day: 5, weight: 30),
        _session('draft-only', day: 7, completed: false),
        _session('invalid', day: 8, weight: double.nan),
      ],
    );

    expect(previous['bench']?.keys, [2]);
    expect(previous['bench']?[2]?.weightKg, 30);
    expect(previous['bench']?[2]?.reps, 8);
  });
}

WorkoutSession _session(
  String id, {
  required int day,
  String ownerId = 'gym',
  String userId = 'athlete',
  String status = 'COMPLETED',
  double? weight,
  bool completed = true,
}) => WorkoutSession(
  id: id,
  routineId: 'routine-$id',
  userId: userId,
  ownerId: ownerId,
  status: status,
  startedAt: DateTime.utc(2026, 11, day),
  exercises: [
    WorkoutSessionExercise(
      exerciseId: 'bench',
      sets: [
        WorkoutSet(setNumber: 1, reps: 10),
        WorkoutSet(
          setNumber: 2,
          weightKg: weight,
          reps: 8,
          completed: completed,
        ),
      ],
    ),
  ],
);
