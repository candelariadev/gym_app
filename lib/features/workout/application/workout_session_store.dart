import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart'
    show
        RecordWorkoutPerformance,
        SessionPerformance,
        ExercisePerformance,
        WorkoutSet,
        WorkoutSetTarget;

import '../domain/workout_session_data.dart';
import '../domain/workout_share_summary.dart';
import '../domain/workout_exercise_metadata.dart';

class WorkoutSessionStore extends ChangeNotifier {
  static const int restSecondsTotal = 60;

  WorkoutSessionStore({
    WorkoutSessionData? initialSession,
    RecordWorkoutPerformance? recordPerformance,
  }) : _recordPerformance = recordPerformance,
       _initialSession = initialSession ?? WorkoutSessionData.empty() {
    reset();
  }

  final WorkoutSessionData _initialSession;
  final RecordWorkoutPerformance? _recordPerformance;
  int _pendingSaves = 0;
  int _generation = 0;
  bool saveFailed = false;
  bool isSaving = false;
  bool _disposed = false;

  Future<void> flushPerformance() async {
    final generation = _generation;
    final record = _recordPerformance;
    if (record == null || _session.sessionId.isEmpty || !hasExercises) return;
    final snapshot = SessionPerformance(
      sessionId: _session.sessionId,
      exercises: [
        for (var i = 0; i < _session.exercises.length; i++)
          if (_session.exercises[i].exerciseId != null)
            ExercisePerformance(
              exerciseId: _session.exercises[i].exerciseId!,
              completed:
                  _seriesByExercise[i].isNotEmpty &&
                  _seriesByExercise[i].every((completed) => completed),
              sets: [
                for (var j = 0; j < _seriesByExercise[i].length; j++)
                  WorkoutSet(
                    setNumber: j + 1,
                    weightKg: _weightsByExercise[i][j],
                    chainWeightKg: _chainWeightsByExercise[i][j],
                    reps: _repsByExercise[i][j],
                    restSeconds: _recordedSet(i, j + 1)?.restSeconds,
                    durationSeconds: _recordedSet(i, j + 1)?.durationSeconds,
                    completed: _seriesByExercise[i][j],
                  ),
              ],
            ),
      ],
    );
    isSaving = true;
    _pendingSaves++;
    if (!_disposed) notifyListeners();
    // Invoke now so the repository captures the current account before awaits.
    // Its durable transaction serializes snapshots and coalesces the outbox.
    final next = record(snapshot);
    try {
      await next;
      if (generation == _generation) saveFailed = false;
    } on Object {
      if (generation == _generation) saveFailed = true;
      rethrow;
    } finally {
      if (generation == _generation) {
        _pendingSaves--;
        isSaving = _pendingSaves > 0;
        if (!_disposed) notifyListeners();
      }
    }
  }

  void _scheduleSave() {
    if (_recordPerformance == null) return;
    // Never debounce durable writes: an app termination must not discard the
    // last edit during a timer window. Remote replay is handled separately.
    unawaited(flushPerformance().catchError((Object _) {}));
  }

  WorkoutSet? _recordedSet(int exerciseIndex, int number) {
    for (final set in _session.exercises[exerciseIndex].recordedSets) {
      if (set.setNumber == number) return set;
    }
    return null;
  }

  late WorkoutSessionData _session;
  late List<bool> _completedExercises;
  late List<List<bool>> _seriesByExercise;
  late List<List<double?>> _weightsByExercise;
  late List<List<double?>> _chainWeightsByExercise;
  late List<List<int?>> _repsByExercise;
  Timer? _restTimer;
  final Stopwatch _restClock = Stopwatch();
  int _restDurationSeconds = 0;
  Timer? _sessionTimer;
  int _remainingRestSeconds = 0;
  Duration _elapsedSessionDuration = Duration.zero;
  int? _activeExerciseIndex;

  WorkoutSessionData get session => _session;
  int get remainingRestSeconds => _remainingRestSeconds;
  Duration get elapsedSessionDuration => _elapsedSessionDuration;
  bool get isRestActive => _remainingRestSeconds > 0;
  int? get activeExerciseIndex => _activeExerciseIndex;
  bool get hasExercises => _session.exercises.isNotEmpty;
  bool get hasProgress => _session.totalExercises > 0;
  int get totalSetsCount => _seriesByExercise.fold(
    0,
    (total, exerciseSets) => total + exerciseSets.length,
  );
  int get completedSetsCount => _seriesByExercise.fold(
    0,
    (total, exerciseSets) =>
        total + exerciseSets.where((completed) => completed).length,
  );
  int get remainingSetsCount => totalSetsCount - completedSetsCount;
  bool get hasCompletedSets => completedSetsCount > 0;
  bool get areAllSetsCompleted =>
      totalSetsCount > 0 && completedSetsCount == totalSetsCount;
  bool get canFinish => hasCompletedSets;
  bool get areAllExercisesCompleted =>
      hasExercises && completedExercisesCount == _session.totalExercises;

  WorkoutShareSummary shareSummary(DateTime completedAt) {
    final exercises = [
      for (var i = 0; i < _session.exercises.length; i++)
        WorkoutShareExercise.fromSets(_session.exercises[i].name, [
          for (var j = 0; j < _seriesByExercise[i].length; j++)
            WorkoutSet(
              setNumber: j + 1,
              weightKg: _weightsByExercise[i][j],
              chainWeightKg: _chainWeightsByExercise[i][j],
              reps: _repsByExercise[i][j],
              completed: _seriesByExercise[i][j],
            ),
        ]),
    ];
    final startedAt = _session.startedAt;
    final duration = _session.status == 'IN_PROGRESS' && startedAt != null
        ? completedAt.difference(startedAt)
        : elapsedSessionDuration;
    return WorkoutShareSummary(
      routineName: _session.routineName,
      completedAt: completedAt,
      duration: duration.isNegative ? Duration.zero : duration,
      exercises: List.unmodifiable(
        exercises.where((exercise) => exercise.sets > 0),
      ),
    );
  }

  void reset() {
    _generation++;
    _pendingSaves = 0;
    isSaving = false;
    saveFailed = false;
    _restTimer?.cancel();
    _restClock.stop();
    _sessionTimer?.cancel();
    _remainingRestSeconds = 0;
    _activeExerciseIndex = null;
    _session = _initialSession;
    _syncFromSession();
    _startSessionTimer();
    notifyListeners();
  }

  void replaceSession(WorkoutSessionData nextSession) {
    _generation++;
    _pendingSaves = 0;
    isSaving = false;
    saveFailed = false;
    _restTimer?.cancel();
    _restClock.stop();
    _sessionTimer?.cancel();
    _remainingRestSeconds = 0;
    _activeExerciseIndex = null;
    _session = nextSession;
    _syncFromSession();
    _startSessionTimer();
    notifyListeners();
  }

  void restoreOrReplaceSession(WorkoutSessionData nextSession) {
    if (!_canPreserveProgressFor(nextSession)) {
      replaceSession(nextSession);
      return;
    }

    _session = nextSession;
    _startSessionTimer();
    if (nextSession.status != 'IN_PROGRESS') skipRest();
    notifyListeners();
  }

  void applyExerciseMetadata(
    Map<String, WorkoutExerciseMetadata> metadataByExerciseId,
  ) {
    if (_session.exercises.isEmpty || metadataByExerciseId.isEmpty) return;

    var changed = false;
    final exercises = _session.exercises
        .map((exercise) {
          final exerciseId = exercise.exerciseId?.trim().toLowerCase();
          if (exerciseId == null || exerciseId.isEmpty) return exercise;
          final metadata = metadataByExerciseId[exerciseId];
          if (metadata == null || identical(exercise.metadata, metadata)) {
            return exercise;
          }
          changed = true;
          return WorkoutExercise(
            order: exercise.order,
            exerciseId: exercise.exerciseId,
            name: _firstNotBlank(metadata.displayName) ?? exercise.name,
            focus: exercise.focus ?? _firstNotBlank(metadata.notes),
            seriesCount: exercise.seriesCount,
            repetitionRange: exercise.repetitionRange,
            isCompleted: exercise.isCompleted,
            imageUrl: _firstNotBlank(metadata.imageUrl) ?? exercise.imageUrl,
            metadata: metadata,
            recordedSets: exercise.recordedSets,
            previousSets: exercise.previousSets,
            plannedRestSeconds: exercise.plannedRestSeconds,
            trainingMethodId: exercise.trainingMethodId,
            seriesTargets: exercise.seriesTargets,
            methodSettings: exercise.methodSettings,
          );
        })
        .toList(growable: false);

    if (!changed) return;
    _session = WorkoutSessionData(
      sessionId: _session.sessionId,
      routineName: _session.routineName,
      dayTitle: _session.dayTitle,
      estimatedDurationMinutes: _session.estimatedDurationMinutes,
      totalSeries: _session.totalSeries,
      exercises: exercises,
      status: _session.status,
      scheduledDay: _session.scheduledDay,
      startedAt: _session.startedAt,
      completedAt: _session.completedAt,
      totalDurationSeconds: _session.totalDurationSeconds,
    );
    notifyListeners();
  }

  String? _firstNotBlank(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  bool _canPreserveProgressFor(WorkoutSessionData nextSession) {
    if (_session.sessionId.isEmpty ||
        _session.sessionId != nextSession.sessionId) {
      return false;
    }
    if (_session.exercises.length != nextSession.exercises.length) return false;

    for (var index = 0; index < _session.exercises.length; index++) {
      final current = _session.exercises[index];
      final next = nextSession.exercises[index];
      if (current.exerciseId != next.exerciseId ||
          current.seriesCount != next.seriesCount) {
        return false;
      }
    }
    return true;
  }

  void _syncFromSession() {
    _completedExercises = _session.exercises
        .map((exercise) => exercise.isCompleted)
        .toList(growable: false);
    _seriesByExercise = _session.exercises
        .map(
          (exercise) =>
              List<bool>.filled(exercise.seriesCount, false, growable: false),
        )
        .toList(growable: false);
    _weightsByExercise = _session.exercises
        .map((exercise) => List<double?>.filled(exercise.seriesCount, null))
        .toList(growable: false);
    _chainWeightsByExercise = _session.exercises
        .map((exercise) => List<double?>.filled(exercise.seriesCount, null))
        .toList(growable: false);
    _repsByExercise = _session.exercises
        .map((exercise) => List<int?>.filled(exercise.seriesCount, null))
        .toList(growable: false);
    _activeExerciseIndex = _session.exercises.isEmpty ? null : 0;
    for (var i = 0; i < _session.exercises.length; i++) {
      for (final set in _session.exercises[i].recordedSets) {
        final j = set.setNumber - 1;
        if (j < 0 || j >= _seriesByExercise[i].length) continue;
        _seriesByExercise[i][j] = set.completed;
        _weightsByExercise[i][j] = set.weightKg;
        _chainWeightsByExercise[i][j] = set.chainWeightKg;
        _repsByExercise[i][j] = set.reps;
      }
      if (_seriesByExercise[i].isNotEmpty &&
          _seriesByExercise[i].every((done) => done)) {
        _completedExercises[i] = true;
      }
    }
  }

  bool isExerciseCompleted(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _completedExercises.length) {
      return false;
    }
    return _completedExercises[exerciseIndex];
  }

  int get completedExercisesCount =>
      _completedExercises.where((completed) => completed).length;

  List<bool> seriesFor(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _seriesByExercise.length) {
      return const [];
    }
    return List<bool>.from(_seriesByExercise[exerciseIndex]);
  }

  List<double?> weightsFor(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _weightsByExercise.length) {
      return const [];
    }
    return List<double?>.from(_weightsByExercise[exerciseIndex]);
  }

  List<double?> chainWeightsFor(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _chainWeightsByExercise.length) {
      return const [];
    }
    return List<double?>.of(_chainWeightsByExercise[exerciseIndex]);
  }

  List<int?> repetitionsFor(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _repsByExercise.length) {
      return const [];
    }
    return List<int?>.from(_repsByExercise[exerciseIndex]);
  }

  WorkoutExercise? exerciseAtOrNull(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _session.exercises.length) {
      return null;
    }
    return _session.exercises[exerciseIndex];
  }

  bool toggleSeries(int exerciseIndex, int seriesIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _seriesByExercise.length) {
      return false;
    }
    final exerciseSeries = _seriesByExercise[exerciseIndex];
    if (seriesIndex < 0 || seriesIndex >= exerciseSeries.length) {
      return false;
    }
    final complete = !exerciseSeries[seriesIndex];
    final weight = _weightsByExercise[exerciseIndex][seriesIndex];
    final chains = _chainWeightsByExercise[exerciseIndex][seriesIndex];
    if (complete &&
        (!_hasSeriesMeasurement(exerciseIndex, seriesIndex) ||
            !_validLoad(weight) ||
            !_validLoad(chains))) {
      return false;
    }
    exerciseSeries[seriesIndex] = complete;
    _activeExerciseIndex = exerciseIndex;
    if (!complete) {
      _completedExercises[exerciseIndex] = false;
    }
    _scheduleSave();
    notifyListeners();
    return true;
  }

  bool _hasSeriesMeasurement(int exerciseIndex, int seriesIndex) =>
      (_repsByExercise[exerciseIndex][seriesIndex] ?? 0) > 0 ||
      (_recordedSet(exerciseIndex, seriesIndex + 1)?.durationSeconds ?? 0) > 0;

  void setSeriesWeight(int exerciseIndex, int seriesIndex, String rawValue) {
    if (exerciseIndex < 0 || exerciseIndex >= _weightsByExercise.length) {
      return;
    }
    final exerciseWeights = _weightsByExercise[exerciseIndex];
    if (seriesIndex < 0 || seriesIndex >= exerciseWeights.length) {
      return;
    }

    final value = rawValue.trim();
    _weightsByExercise[exerciseIndex][seriesIndex] = value.isEmpty
        ? null
        : double.tryParse(value.replaceAll(',', '.'));
    _scheduleSave();
    notifyListeners();
  }

  static bool _validLoad(double? load) =>
      load == null || (load.isFinite && load >= 0 && load <= 10000);

  void setSeriesChainWeight(int exerciseIndex, int seriesIndex, String raw) {
    final value = double.tryParse(raw.trim().replaceAll(',', '.'));
    if (!_validLoad(value) || (raw.trim().isNotEmpty && value == null)) return;
    _chainWeightsByExercise[exerciseIndex][seriesIndex] = value;
    _scheduleSave();
    notifyListeners();
  }

  void useSetTarget(
    int exerciseIndex,
    int seriesIndex,
    WorkoutSetTarget target,
  ) {
    if (_seriesByExercise[exerciseIndex][seriesIndex]) return;
    if (target.weightKg != null) {
      _weightsByExercise[exerciseIndex][seriesIndex] = target.weightKg;
    }
    if (target.chainWeightKg != null) {
      _chainWeightsByExercise[exerciseIndex][seriesIndex] =
          target.chainWeightKg;
    }
    _repsByExercise[exerciseIndex][seriesIndex] = target.reps;
    _scheduleSave();
    notifyListeners();
  }

  void setSeriesRepetitions(
    int exerciseIndex,
    int seriesIndex,
    String rawValue,
  ) {
    if (exerciseIndex < 0 || exerciseIndex >= _repsByExercise.length) {
      return;
    }
    final exerciseRepetitions = _repsByExercise[exerciseIndex];
    if (seriesIndex < 0 || seriesIndex >= exerciseRepetitions.length) {
      return;
    }

    final value = rawValue.trim();
    exerciseRepetitions[seriesIndex] = value.isEmpty
        ? null
        : int.tryParse(value);
    if (_seriesByExercise[exerciseIndex][seriesIndex] &&
        !_hasSeriesMeasurement(exerciseIndex, seriesIndex)) {
      _seriesByExercise[exerciseIndex][seriesIndex] = false;
      _completedExercises[exerciseIndex] = false;
    }
    _scheduleSave();
    notifyListeners();
  }

  void usePreviousSet(int exerciseIndex, int seriesIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _session.exercises.length) return;
    final series = _seriesByExercise[exerciseIndex];
    if (seriesIndex < 0 ||
        seriesIndex >= series.length ||
        series[seriesIndex]) {
      return;
    }
    final previous =
        _session.exercises[exerciseIndex].previousSets[seriesIndex + 1];
    if (previous == null) return;
    _weightsByExercise[exerciseIndex][seriesIndex] = previous.weightKg;
    _chainWeightsByExercise[exerciseIndex][seriesIndex] =
        previous.chainWeightKg;
    _repsByExercise[exerciseIndex][seriesIndex] = previous.reps;
    _scheduleSave();
    notifyListeners();
  }

  void startRestTimer({int? seconds}) {
    _restTimer?.cancel();
    _restClock
      ..stop()
      ..reset();
    _restDurationSeconds = seconds == null || seconds < 0
        ? restSecondsTotal
        : seconds;
    _remainingRestSeconds = _restDurationSeconds;
    notifyListeners();
    if (_remainingRestSeconds == 0) return;

    _restClock.start();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final remaining = _restDurationSeconds - _restClock.elapsed.inSeconds;
      if (remaining <= 0) {
        skipRest();
        return;
      }
      _remainingRestSeconds = remaining;
      notifyListeners();
    });
  }

  void skipRest() {
    _restTimer?.cancel();
    _restClock.stop();
    if (_remainingRestSeconds == 0) return;
    _remainingRestSeconds = 0;
    notifyListeners();
  }

  void _startSessionTimer() {
    _sessionTimer?.cancel();
    _updateElapsedSessionDuration();

    if (_session.startedAt == null ||
        _session.completedAt != null ||
        _session.status != 'IN_PROGRESS') {
      return;
    }

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateElapsedSessionDuration();
      notifyListeners();
    });
  }

  void _updateElapsedSessionDuration() {
    final storedDuration = _session.totalDurationSeconds;
    if (_session.status != 'IN_PROGRESS' && storedDuration != null) {
      _elapsedSessionDuration = Duration(
        seconds: storedDuration < 0 ? 0 : storedDuration,
      );
      return;
    }

    final startedAt = _session.startedAt;
    if (startedAt == null) {
      _elapsedSessionDuration = Duration.zero;
      return;
    }

    final end = _session.completedAt ?? DateTime.now();
    final elapsed = end.difference(startedAt);
    _elapsedSessionDuration = elapsed.isNegative ? Duration.zero : elapsed;
  }

  void completeExercise(int exerciseIndex) {
    if (exerciseIndex < 0 || exerciseIndex >= _completedExercises.length) {
      return;
    }
    _completedExercises[exerciseIndex] = true;
    _scheduleSave();
    if (_activeExerciseIndex == exerciseIndex) {
      _activeExerciseIndex = null;
      skipRest();
    }
    notifyListeners();
  }

  bool canOpenExercise(int exerciseIndex) {
    if (!isRestActive) {
      return true;
    }

    return exerciseIndex == _activeExerciseIndex;
  }

  WorkoutExercise exerciseAt(int exerciseIndex) =>
      _session.exercises[exerciseIndex];

  WorkoutExercise? nextExerciseAfter(int exerciseIndex) {
    final nextIndex = exerciseIndex + 1;
    if (nextIndex >= _session.exercises.length) {
      return null;
    }
    return _session.exercises[nextIndex];
  }

  @override
  void dispose() {
    _disposed = true;
    _restTimer?.cancel();
    _restClock.stop();
    _sessionTimer?.cancel();
    super.dispose();
  }
}
