import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:gymsas_clients/gymsas_clients.dart' as clients;

import '../../workout/domain/workout_exercise_metadata.dart';

class RoutineDraft {
  const RoutineDraft({
    required this.name,
    required this.durationWeeks,
    required this.days,
  });

  factory RoutineDraft.fromWorkout(Workout workout) => RoutineDraft(
    name: workout.name,
    durationWeeks: workout.durationWeeks ?? minimumDurationWeeks,
    days: [
      for (final day in workout.days ?? const <WorkoutDayPlan>[])
        RoutineDayDraft(
          day: day.day,
          exercises: [
            for (final exercise in day.exercises)
              RoutineExerciseDraft(
                exerciseId: exercise.exerciseId,
                name: exercise.name,
                focus: '',
                sets: exercise.sets,
                reps: exercise.reps,
                restSeconds: exercise.restSeconds,
                notes: exercise.notes,
                trainingMethodId: exercise.trainingMethodId,
                seriesTargets: exercise.seriesTargets,
                methodSettings: exercise.methodSettings,
              ),
          ],
        ),
      if (workout.days?.isNotEmpty != true)
        const RoutineDayDraft(day: WorkoutDay.monday, exercises: []),
    ],
  );

  static const int minimumDurationWeeks = 4;
  static const int maximumDurationWeeks = 52;

  final String name;
  final int durationWeeks;
  final List<RoutineDayDraft> days;

  int get totalExercises =>
      days.fold(0, (total, day) => total + day.exercises.length);

  bool get hasValidDuration =>
      durationWeeks >= minimumDurationWeeks &&
      durationWeeks <= maximumDurationWeeks;

  List<RoutineDayDraft> get daysWithoutExercises =>
      days.where((day) => day.exercises.isEmpty).toList(growable: false);

  AssignWorkoutCommand toCommand({
    required String userId,
    required DateTime startDate,
    String? notes,
  }) => AssignWorkoutCommand(
    userId: userId,
    name: name.trim(),
    startDate: startDate,
    durationWeeks: durationWeeks,
    notes: notes,
    days: days
        .map(
          (day) => WorkoutDayPlan(
            day: day.day,
            exercises: day.exercises
                .map(
                  (exercise) => WorkoutExercise(
                    exerciseId: exercise.exerciseId,
                    name: exercise.name,
                    sets: exercise.sets,
                    reps: exercise.reps,
                    restSeconds: exercise.restSeconds,
                    notes: exercise.notes == '' ? null : exercise.notes,
                    trainingMethodId: exercise.trainingMethodId,
                    seriesTargets: exercise.seriesTargets,
                    methodSettings: exercise.trainingMethodId == null
                        ? const []
                        : exercise.methodSettings,
                  ),
                )
                .toList(growable: false),
          ),
        )
        .toList(growable: false),
  );
}

Workout managedAssignedWorkout(clients.AssignedWorkout workout) => Workout(
  routineId: workout.routineId,
  callerId: workout.callerId,
  userId: workout.userId,
  name: workout.name,
  status: workout.status,
  startDate: workout.startDate,
  durationWeeks: workout.durationWeeks,
  version: workout.version,
  notes: workout.notes,
  days: [
    for (final day in workout.days)
      if (WorkoutDay.fromApiValue(day.day?.name) case final scheduled?)
        WorkoutDayPlan(
          day: scheduled,
          exercises: [
            for (final exercise in day.exercises)
              WorkoutExercise(
                exerciseId: exercise.exerciseId,
                name: readableExerciseId(exercise.exerciseId),
                sets: exercise.sets ?? 3,
                reps: exercise.reps ?? 10,
                restSeconds: exercise.restSeconds ?? 60,
                notes: exercise.notes,
                trainingMethodId: exercise.trainingMethodId,
                seriesTargets: exercise.seriesTargets,
                methodSettings: exercise.methodSettings,
              ),
          ],
        ),
  ],
);

class RoutineDayDraft {
  const RoutineDayDraft({required this.day, required this.exercises});

  final WorkoutDay day;
  final List<RoutineExerciseDraft> exercises;

  RoutineDayDraft copyWith({List<RoutineExerciseDraft>? exercises}) =>
      RoutineDayDraft(day: day, exercises: exercises ?? this.exercises);
}

class RoutineExerciseDraft {
  const RoutineExerciseDraft({
    required this.exerciseId,
    required this.name,
    required this.focus,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.notes,
    this.trainingMethodId,
    this.seriesTargets = const [],
    this.methodSettings = const [],
  });

  static const int maximumSets = 100;
  static const int maximumReps = 1000;
  static const int maximumRestSeconds = 3600;

  static bool isValidCount(int value, int maximum) =>
      value >= 1 && value <= maximum;

  final String exerciseId;
  final String name;
  final String focus;
  final int sets;
  final int reps;
  final int restSeconds;
  final String? notes;
  final String? trainingMethodId;
  final List<WorkoutSetTarget> seriesTargets;
  final List<WorkoutMethodSetting> methodSettings;

  RoutineExerciseDraft copyWith({
    String? name,
    int? sets,
    int? reps,
    int? restSeconds,
    String? notes,
    String? trainingMethodId,
    bool clearTrainingMethod = false,
    List<WorkoutSetTarget>? seriesTargets,
    List<WorkoutMethodSetting>? methodSettings,
  }) => RoutineExerciseDraft(
    exerciseId: exerciseId,
    name: name ?? this.name,
    focus: focus,
    sets: seriesTargets?.isNotEmpty == true
        ? seriesTargets!.length
        : sets ?? this.sets,
    reps: reps ?? this.reps,
    restSeconds: restSeconds ?? this.restSeconds,
    notes: notes ?? this.notes,
    trainingMethodId: clearTrainingMethod
        ? null
        : trainingMethodId ?? this.trainingMethodId,
    seriesTargets: seriesTargets ?? this.seriesTargets,
    methodSettings: methodSettings ?? this.methodSettings,
  );
}

class AssignRoutineArgs {
  const AssignRoutineArgs({this.routine, this.preselectedClients = const []});

  final RoutineDraft? routine;
  final List<AssignableClient> preselectedClients;
}

class AssignableClient {
  const AssignableClient({
    required this.id,
    required this.userId,
    required this.name,
  });

  final String id;
  final String userId;
  final String name;
}
