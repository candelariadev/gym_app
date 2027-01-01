import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:gymsas_workouts/gymsas_workouts.dart';

import 'workout_exercise_metadata_resolver.dart';
import '../domain/workout_exercise_metadata.dart';

class AdvisedWorkoutItem {
  const AdvisedWorkoutItem({
    required this.workout,
    this.activeSession,
    this.todayPlan,
    this.todayDay,
    this.isCurrentMonthPlan,
    required this.canStartRoutine,
    required this.availableDayPlans,
  });

  final Workout workout;
  final WorkoutSession? activeSession;
  final WorkoutDayPlan? todayPlan;
  final WorkoutDay? todayDay;
  final bool? isCurrentMonthPlan;
  final bool canStartRoutine;
  final List<WorkoutDayPlan> availableDayPlans;

  List<WorkoutDay> get availableDays =>
      availableDayPlans.map((plan) => plan.day).toList(growable: false);

  bool get hasActiveSession =>
      activeSession != null && _isActiveStatus(activeSession!.status);

  bool get canContinue {
    return activeSession != null;
  }

  AdvisedWorkoutItem withExerciseNames(
    Map<String, WorkoutExerciseMetadata> metadata,
  ) => AdvisedWorkoutItem(
    workout: workout.copyWith(
      days: workout.days?.map(metadata.nameExercises).toList(growable: false),
    ),
    activeSession: activeSession,
    todayPlan: todayPlan == null ? null : metadata.nameExercises(todayPlan!),
    todayDay: todayDay,
    isCurrentMonthPlan: isCurrentMonthPlan,
    canStartRoutine: canStartRoutine,
    availableDayPlans: availableDayPlans
        .map(metadata.nameExercises)
        .toList(growable: false),
  );

  bool get isInProgress =>
      activeSession?.status == WorkoutSessionStatus.inProgress.value;

  bool get isPaused =>
      activeSession?.status == WorkoutSessionStatus.paused.value;

  static bool _isActiveStatus(String rawStatus) {
    return rawStatus == WorkoutSessionStatus.inProgress.value ||
        rawStatus == WorkoutSessionStatus.paused.value;
  }
}

class MyWorkoutsController extends ChangeNotifier {
  MyWorkoutsController({
    required GetMyWorkoutsUseCase getMyWorkouts,
    required GetMyWorkoutSessionsUseCase getMyWorkoutSessions,
    required StartWorkoutSessionUseCase startWorkoutSession,
    required PauseWorkoutSessionUseCase pauseWorkoutSession,
    required FinishWorkoutSessionUseCase finishWorkoutSession,
    required WorkoutExerciseMetadataResolver exerciseMetadataResolver,
    Future<void> Function()? refreshSnapshots,
    DateTime Function()? nowProvider,
  }) : _getMyWorkouts = getMyWorkouts,
       _getMyWorkoutSessions = getMyWorkoutSessions,
       _startWorkoutSession = startWorkoutSession,
       _pauseWorkoutSession = pauseWorkoutSession,
       _finishWorkoutSession = finishWorkoutSession,
       _exerciseMetadataResolver = exerciseMetadataResolver,
       _refreshSnapshots = refreshSnapshots,
       _nowProvider = nowProvider ?? DateTime.now;

  final GetMyWorkoutsUseCase _getMyWorkouts;
  final GetMyWorkoutSessionsUseCase _getMyWorkoutSessions;
  final StartWorkoutSessionUseCase _startWorkoutSession;
  final PauseWorkoutSessionUseCase _pauseWorkoutSession;
  final FinishWorkoutSessionUseCase _finishWorkoutSession;
  final WorkoutExerciseMetadataResolver _exerciseMetadataResolver;
  final Future<void> Function()? _refreshSnapshots;
  final DateTime Function() _nowProvider;

  bool isLoading = false;
  bool isActionRunning = false;

  WorkoutErrorCode? errorCode;
  List<AdvisedWorkoutItem> workouts = const [];
  List<WorkoutSession> sessions = const [];
  int completedWorkoutsCount = 0;
  List<DateTime> completedWorkoutDays = const [];

  double? get latestRecordedSetCompletion {
    DateTime? latestDate;
    double? completion;
    for (final session in sessions.where(_isCompletedSession)) {
      final date = session.completedAt ?? session.startedAt;
      if (date == null || (latestDate != null && !date.isAfter(latestDate))) {
        continue;
      }
      final value = session.plannedSetCompletion;
      if (value == null) continue;
      completion = value;
      latestDate = date;
    }
    return completion;
  }

  Map<String, WorkoutExerciseMetadata> exerciseMetadata = const {};
  bool isLoadingExerciseMetadata = false;
  Set<String> _metadataExerciseIds = const {};
  int _metadataRevision = 0;

  final Set<String> _busyRoutineIds = <String>{};
  int _generation = 0;
  bool _disposed = false;

  void clear() {
    _generation++;
    isLoading = false;
    isActionRunning = false;
    errorCode = null;
    workouts = const [];
    sessions = const [];
    exerciseMetadata = const {};
    isLoadingExerciseMetadata = false;
    _metadataExerciseIds = const {};
    _metadataRevision++;
    completedWorkoutsCount = 0;
    completedWorkoutDays = const [];
    _busyRoutineIds.clear();
    _exerciseMetadataResolver.clear();
    _notify();
  }

  bool isRoutineBusy(String routineId) => _busyRoutineIds.contains(routineId);

  Future<void> refresh() => load(refreshFromServer: true);

  Future<void> load({bool refreshFromServer = false}) async {
    if (isLoading) return;
    final generation = _generation;
    final now = _nowProvider();

    isLoading = true;
    errorCode = null;
    _notify();

    try {
      if (refreshFromServer) await _refreshSnapshots?.call();
      if (_disposed || generation != _generation) return;
      final results = await Future.wait([
        _getMyWorkouts(activeOnly: false),
        _getMyWorkoutSessions(activeOnly: false),
      ]);
      if (_disposed || generation != _generation) return;
      final workouts = results[0] as List<Workout>;
      final sessions = results[1] as List<WorkoutSession>;
      final completedSessions = sessions
          .where(_isCompletedSession)
          .toList(growable: false);
      this.workouts = _withExerciseNames(
        _toWorkoutItems(workouts, sessions, now: now),
      );
      this.sessions = sessions;
      completedWorkoutsCount = completedSessions.length;
      completedWorkoutDays = _collectCompletedWorkoutDays(completedSessions);
      // Metadata/media must not delay opening a cached routine offline.
      _loadExerciseMetadata(
        workouts: workouts,
        sessions: sessions,
        refresh: refreshFromServer,
      );
    } on Object {
      if (_disposed || generation != _generation) return;
      errorCode = const WorkoutException(WorkoutErrorCode.unexpected).code;
    } finally {
      if (!_disposed && generation == _generation) {
        isLoading = false;
        _notify();
      }
    }
  }

  List<AdvisedWorkoutItem> _withExerciseNames(List<AdvisedWorkoutItem> items) =>
      items
          .map((item) => item.withExerciseNames(exerciseMetadata))
          .toList(growable: false);

  void _loadExerciseMetadata({
    required List<Workout> workouts,
    required List<WorkoutSession> sessions,
    required bool refresh,
  }) {
    final exerciseIds = <String>{};

    for (final workout in workouts) {
      for (final day in workout.days ?? const []) {
        for (final exercise in day.exercises) {
          final exerciseId = exercise.exerciseId.trim();
          if (exerciseId.isNotEmpty) {
            exerciseIds.add(exerciseId);
          }
        }
      }
    }

    for (final session in sessions) {
      for (final exercise in session.exercises) {
        final exerciseId = exercise.exerciseId.trim();
        if (exerciseId.isNotEmpty) {
          exerciseIds.add(exerciseId);
        }
      }
    }

    if (!refresh && setEquals(exerciseIds, _metadataExerciseIds)) return;
    _metadataExerciseIds = exerciseIds;
    _resolveExerciseMetadata(refresh: refresh);
  }

  /// Asks the catalog again for the exercises it has not returned yet.
  void retryExerciseMetadata() {
    if (isLoadingExerciseMetadata) return;
    _resolveExerciseMetadata();
    _notify();
  }

  void _resolveExerciseMetadata({bool refresh = false}) {
    final revision = ++_metadataRevision;
    isLoadingExerciseMetadata = true;
    unawaited(
      _exerciseMetadataResolver
          .resolve(_metadataExerciseIds, refresh: refresh)
          .then((value) {
            if (!_disposed && revision == _metadataRevision) {
              exerciseMetadata = value;
              workouts = _withExerciseNames(workouts);
              _notify();
            }
          })
          .catchError((Object _) {})
          .whenComplete(() {
            if (_disposed || revision != _metadataRevision) return;
            isLoadingExerciseMetadata = false;
            _notify();
          }),
    );
  }

  Future<WorkoutSession?> startRoutine(
    AdvisedWorkoutItem item, {
    required WorkoutDay scheduledDay,
  }) async {
    if (!item.canStartRoutine) return null;
    final routineId = item.workout.routineId;

    final isSupportedDay = item.availableDays.contains(scheduledDay);
    if (!isSupportedDay) {
      return null;
    }

    if (_busyRoutineIds.contains(routineId)) return null;

    _busyRoutineIds.add(routineId);
    isActionRunning = true;
    errorCode = null;
    _notify();

    try {
      final session = await _startWorkoutSession(
        StartWorkoutSessionCommand(
          routineId: routineId,
          scheduledDay: scheduledDay.apiValue,
        ),
      );
      await load();
      return session;
    } on Object catch (error) {
      errorCode = error is WorkoutException
          ? error.code
          : const WorkoutException(WorkoutErrorCode.unexpected).code;
      return null;
    } finally {
      _busyRoutineIds.remove(routineId);
      isActionRunning = false;
      _notify();
    }
  }

  Future<bool> pauseRoutine(AdvisedWorkoutItem item) async {
    final session = item.activeSession;
    if (session == null) return false;
    return pauseSession(session.id);
  }

  Future<bool> pauseSession(String sessionId) async {
    final session = _sessionById(sessionId);
    if (session == null || !session.isActive) {
      return false;
    }
    if (_busyRoutineIds.contains(session.routineId)) return false;

    return _runSessionAction(
      sessionId: session.id,
      routineId: session.routineId,
      action: () => _pauseWorkoutSession(session.id),
      onSuccess: () => true,
    );
  }

  Future<bool> finishRoutine(AdvisedWorkoutItem item) async {
    final session = item.activeSession;
    if (session == null) return false;
    return finishSession(session.id);
  }

  Future<bool> finishSession(String sessionId) async {
    final session = _sessionById(sessionId);
    if (session == null || !session.isActive) return false;
    if (_busyRoutineIds.contains(session.routineId)) return false;

    return _runSessionAction(
      sessionId: session.id,
      routineId: session.routineId,
      action: () => _finishWorkoutSession(session.id),
      onSuccess: () => true,
    );
  }

  WorkoutSession? _sessionById(String sessionId) {
    final normalizedId = sessionId.trim();
    if (normalizedId.isEmpty) return null;

    for (final session in sessions) {
      if (session.id == normalizedId) return session;
    }
    return null;
  }

  Future<bool> _runSessionAction({
    required String sessionId,
    required String routineId,
    required Future<WorkoutSession> Function() action,
    required bool Function() onSuccess,
  }) async {
    _busyRoutineIds.add(routineId);
    isActionRunning = true;
    errorCode = null;
    _notify();

    try {
      await action();
      await load();
      return onSuccess();
    } on Object catch (error) {
      errorCode = error is WorkoutException
          ? error.code
          : const WorkoutException(WorkoutErrorCode.unexpected).code;
      return false;
    } finally {
      _busyRoutineIds.remove(routineId);
      isActionRunning = false;
      _notify();
    }
  }

  void _notify() {
    if (_disposed || !hasListeners) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }

  List<AdvisedWorkoutItem> _toWorkoutItems(
    List<Workout> workouts,
    List<WorkoutSession> sessions, {
    required DateTime now,
  }) {
    final byRoutine = <String, List<WorkoutSession>>{};
    for (final session in sessions) {
      if (!_isActiveStatus(session.status)) continue;
      byRoutine.putIfAbsent(session.routineId, () => []).add(session);
    }

    final orderedByDate = workouts.toList()
      ..sort((left, right) {
        final leftDate = left.startDate;
        final rightDate = right.startDate;
        if (leftDate == null && rightDate == null) return 0;
        if (leftDate == null) return 1;
        if (rightDate == null) return -1;
        return rightDate.compareTo(leftDate);
      });

    final items = orderedByDate
        .map((workout) {
          final active = _activeSessionFor(workout.routineId, byRoutine);
          final todayDay = _dayFromNow(now);
          final workoutDays = workout.days ?? const <WorkoutDayPlan>[];
          final todayPlan = workoutDays
              .where((day) => day.day == todayDay)
              .firstOrNull;
          final available = workoutDays
              .where((day) => day.exercises.isNotEmpty)
              .toList(growable: false);

          final isCurrentMonthPlan =
              workout.isCurrentMonthPlan ?? _isCurrentMonthPlan(workout, now);

          return AdvisedWorkoutItem(
            workout: workout,
            activeSession: active,
            todayPlan: todayPlan,
            todayDay: todayPlan == null ? null : todayDay,
            isCurrentMonthPlan: isCurrentMonthPlan,
            canStartRoutine: active == null && available.isNotEmpty,
            availableDayPlans: available,
          );
        })
        .toList(growable: false);

    final currentMonth = items
        .where((item) => item.isCurrentMonthPlan == true)
        .toList(growable: false);
    final other = items
        .where((item) => item.isCurrentMonthPlan != true)
        .toList(growable: false);

    return [...currentMonth, ...other];
  }

  WorkoutSession? _activeSessionFor(
    String routineId,
    Map<String, List<WorkoutSession>> byRoutine,
  ) {
    final candidates = byRoutine[routineId];
    if (candidates == null || candidates.isEmpty) return null;

    candidates.sort((left, right) {
      final leftStarted = left.startedAt;
      final rightStarted = right.startedAt;
      if (leftStarted == null && rightStarted == null) return 0;
      if (leftStarted == null) return 1;
      if (rightStarted == null) return -1;
      return rightStarted.compareTo(leftStarted);
    });

    return candidates.firstWhere(
      (session) =>
          session.status == WorkoutSessionStatus.inProgress.value ||
          session.status == WorkoutSessionStatus.paused.value,
      orElse: () => candidates.first,
    );
  }

  bool _isCurrentMonthPlan(Workout workout, DateTime now) {
    final startDate = workout.startDate;
    final durationWeeks = workout.durationWeeks;
    if (startDate == null || durationWeeks == null || durationWeeks <= 0) {
      return false;
    }

    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final monthStart = DateTime(now.year, now.month);
    final monthEnd = now.month == 12
        ? DateTime(now.year + 1, 1)
        : DateTime(now.year, now.month + 1);

    final plannedEnd = start.add(Duration(days: durationWeeks * 7 - 1));
    return plannedEnd.isAfter(monthStart) &&
        !start.isAfter(monthEnd) &&
        !start.isAfter(plannedEnd) &&
        !start.isAfter(monthEnd) &&
        !plannedEnd.isBefore(monthStart);
  }

  static WorkoutDay _dayFromNow(DateTime now) {
    return WorkoutDay.values[(now.weekday - 1).clamp(0, 6)];
  }

  static bool _isActiveStatus(String status) {
    return status == WorkoutSessionStatus.inProgress.value ||
        status == WorkoutSessionStatus.paused.value;
  }

  static bool _isCompletedSession(WorkoutSession session) {
    return WorkoutSessionStatus.fromString(session.status) ==
        WorkoutSessionStatus.completed;
  }

  static List<DateTime> _collectCompletedWorkoutDays(
    List<WorkoutSession> completedSessions,
  ) {
    final uniqueDays = <int>{};
    for (final session in completedSessions) {
      final completedAt = (session.completedAt ?? session.startedAt)?.toLocal();
      if (completedAt == null) continue;

      final key =
          (completedAt.year * 10000) +
          (completedAt.month * 100) +
          completedAt.day;
      uniqueDays.add(key);
    }

    return uniqueDays
        .map((key) {
          final day = key % 100;
          final month = (key ~/ 100) % 100;
          final year = key ~/ 10000;
          return DateTime(year, month, day);
        })
        .toList(growable: false)
      ..sort();
  }
}

extension _FirstOrNullWorkoutDayPlan<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
