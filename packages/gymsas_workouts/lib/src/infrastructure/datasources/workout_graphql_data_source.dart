import '../workout_method_setting_codec.dart';
import '../workout_set_target_codec.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';

import '../../domain/entities/assign_workout_command.dart';
import '../../domain/entities/start_workout_session_command.dart';

class WorkoutGraphQlDataSource {
  const WorkoutGraphQlDataSource(this._client);

  static const _queryWorkoutsDocument = r'''
    query MyWorkouts($activeOnly: Boolean) {
      myWorkouts(activeOnly: $activeOnly) {
        routineId
        callerId
        version
        userId
        name
        status
        startDate
        endDate
        durationWeeks
        notes
        isCurrentMonthPlan
        days {
          day
          exercises {
            exerciseId
            sets
            reps
            restSeconds
            notes
            trainingMethodId
            seriesTargets { reps weightKg chainWeightKg waveNumber }
            methodSettings { key values }
          }
        }
      }
    }
  ''';

  static const _querySessionsDocument = r'''
    query MyWorkoutSessions($activeOnly: Boolean) {
      myWorkoutSessions(activeOnly: $activeOnly) {
        id
        ownerId
        routineId
        scheduledDay
        userId
        status
        notes
        totalDurationSeconds
        startedAt
        completedAt
        exercises {
          exerciseId
          plannedSets
          plannedReps
          plannedRestSeconds
          trainingMethodId
          seriesTargets { reps weightKg chainWeightKg waveNumber }
          methodSettings { key values }
          sets { setNumber weightKg chainWeightKg reps restSeconds durationSeconds completed }
        }
      }
    }
  ''';

  static const _startSessionDocument = r'''
    mutation StartWorkoutSession($input: StartWorkoutSessionInput!) {
      startWorkoutSession(input: $input) {
        id
        ownerId
        routineId
        scheduledDay
        userId
        status
        notes
        totalDurationSeconds
        startedAt
        completedAt
        exercises {
          exerciseId
          plannedSets
          plannedReps
          plannedRestSeconds
          trainingMethodId
          seriesTargets { reps weightKg chainWeightKg waveNumber }
          methodSettings { key values }
          sets { setNumber weightKg chainWeightKg reps restSeconds durationSeconds completed }
        }
      }
    }
  ''';

  static const _pauseSessionDocument = r'''
    mutation PauseWorkoutSession($sessionId: ID!) {
      pauseWorkoutSession(sessionId: $sessionId) {
        id
        ownerId
        routineId
        scheduledDay
        userId
        status
        notes
        totalDurationSeconds
        startedAt
        completedAt
      }
    }
  ''';

  static const _finishSessionDocument = r'''
    mutation FinishWorkoutSession($sessionId: ID!, $completedAt: String) {
      finishWorkoutSession(sessionId: $sessionId, completedAt: $completedAt) {
        id
        ownerId
        routineId
        scheduledDay
        userId
        status
        notes
        totalDurationSeconds
        startedAt
        completedAt
      }
    }
  ''';

  static const _assignDocument = r'''
    mutation AssignWorkout($input: AssignWorkoutInput!) {
      assignWorkout(input: $input) {
        routineId
        userId
        name
        status
      }
    }
  ''';

  final GraphQlClient _client;

  Future<Map<String, dynamic>> update(
    String routineId,
    int? version,
    AssignWorkoutCommand command,
    String token,
  ) async {
    final data = await _client.execute(
      document:
          r'''mutation UpdateWorkout($id: ID!, $version: Int, $input: AssignWorkoutInput!) {
        updateWorkout(routineId: $id, version: $version, input: $input) {
          routineId callerId userId name status version startDate endDate durationWeeks notes
          days {
            day
            exercises {
              exerciseId sets reps restSeconds notes trainingMethodId
              seriesTargets { reps weightKg chainWeightKg waveNumber }
              methodSettings { key values }
            }
          }
        }
      }''',
      accessToken: token,
      variables: {
        'id': routineId,
        'version': version,
        'input': _input(command, includeUniformSeries: true),
      },
    );
    final raw = data['updateWorkout'];
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('updateWorkout');
    }
    return raw;
  }

  Future<void> delete(String routineId, int? version, String token) async {
    final data = await _client.execute(
      document: r'''mutation DeleteWorkout($id: ID!, $version: Int) {
        deleteWorkout(routineId: $id, version: $version)
      }''',
      accessToken: token,
      variables: {'id': routineId, 'version': version},
    );
    if (data['deleteWorkout'] != true) {
      throw const FormatException('deleteWorkout');
    }
  }

  Future<Map<String, dynamic>> assign({
    required AssignWorkoutCommand command,
    required String accessToken,
  }) async {
    final data = await _client.execute(
      document: _assignDocument,
      accessToken: accessToken,
      variables: {'input': _input(command)},
    );
    final raw = data['assignWorkout'];
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('assignWorkout');
    }
    return raw;
  }

  Future<List<Map<String, dynamic>>> workouts({
    required String accessToken,
    bool activeOnly = true,
  }) async {
    final data = await _client.execute(
      document: _queryWorkoutsDocument,
      accessToken: accessToken,
      variables: {'activeOnly': activeOnly},
    );
    final raw = data['myWorkouts'];
    if (raw is! List) {
      throw const FormatException('myWorkouts');
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> sessions({
    required String accessToken,
    bool activeOnly = true,
  }) async {
    final data = await _client.execute(
      document: _querySessionsDocument,
      accessToken: accessToken,
      variables: {'activeOnly': activeOnly},
    );
    final raw = data['myWorkoutSessions'];
    if (raw is! List) {
      throw const FormatException('myWorkoutSessions');
    }
    return raw.whereType<Map<String, dynamic>>().toList(growable: false);
  }

  Future<Map<String, dynamic>> startSession({
    required StartWorkoutSessionCommand command,
    required String accessToken,
  }) async {
    final data = await _client.execute(
      document: _startSessionDocument,
      accessToken: accessToken,
      variables: {'input': _startInput(command)},
    );
    final raw = data['startWorkoutSession'];
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('startWorkoutSession');
    }
    return raw;
  }

  Future<Map<String, dynamic>> pauseSession({
    required String sessionId,
    required String accessToken,
  }) async {
    final data = await _client.execute(
      document: _pauseSessionDocument,
      accessToken: accessToken,
      variables: {'sessionId': sessionId},
    );
    final raw = data['pauseWorkoutSession'];
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('pauseWorkoutSession');
    }
    return raw;
  }

  Future<Map<String, dynamic>> finishSession({
    DateTime? completedAt,
    required String sessionId,
    required String accessToken,
  }) async {
    final data = await _client.execute(
      document: _finishSessionDocument,
      accessToken: accessToken,
      variables: {
        'sessionId': sessionId,
        if (completedAt != null)
          'completedAt': completedAt.toUtc().toIso8601String(),
      },
    );
    final raw = data['finishWorkoutSession'];
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('finishWorkoutSession');
    }
    return raw;
  }

  Map<String, dynamic> _input(
    AssignWorkoutCommand command, {
    bool includeUniformSeries = false,
  }) => {
    'userId': command.userId,
    'name': command.name.trim(),
    'startDate': _date(command.startDate),
    'durationWeeks': command.durationWeeks,
    'days': command.days
        .map(
          (day) => {
            'day': day.day.apiValue,
            'exercises': day.exercises
                .map(
                  (exercise) => {
                    'exerciseId': exercise.exerciseId,
                    'sets': exercise.sets,
                    'reps': exercise.reps,
                    'restSeconds': exercise.restSeconds,
                    'notes': exercise.notes,
                    if (exercise.trainingMethodId != null)
                      'trainingMethodId': exercise.trainingMethodId,
                    if (includeUniformSeries ||
                        exercise.seriesTargets.isNotEmpty)
                      'seriesTargets': exercise.seriesTargets
                          .map(WorkoutSetTargetCodec.write)
                          .toList(growable: false),
                    if (includeUniformSeries ||
                        exercise.methodSettings.isNotEmpty)
                      'methodSettings': exercise.methodSettings
                          .map(WorkoutMethodSettingCodec.write)
                          .toList(growable: false),
                  },
                )
                .toList(growable: false),
          },
        )
        .toList(growable: false),
    'notes': command.notes,
  };

  Map<String, dynamic> _startInput(StartWorkoutSessionCommand command) => {
    if (command.clientRequestId != null)
      'clientRequestId': command.clientRequestId,
    if (command.startedAt != null)
      'startedAt': command.startedAt!.toUtc().toIso8601String(),
    'routineId': command.routineId,
    'scheduledDay': command.scheduledDay,
    'userId': command.userId,
  };

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
