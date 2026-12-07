import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:gymsas_offline/gymsas_offline.dart';
import '../../domain/entities/assign_workout_command.dart';
import '../../domain/entities/start_workout_session_command.dart';
import '../../domain/entities/workout.dart';
import '../../domain/entities/workout_session.dart';
import '../../domain/entities/workout_session_exercise.dart';
import '../../domain/entities/session_performance.dart';
import '../../domain/entities/workout_progress.dart';
import '../../domain/ports/workout_repository.dart';
import '../../domain/ports/confirmed_workout_cache_port.dart';
import '../../domain/ports/workout_progress_repository.dart';
import '../../domain/workout_error.dart';
import 'workout_local_codec.dart';

/// Local snapshots and the outbox are committed together before acknowledging UI.
/// Only this repository knows remote/local IDs and the synchronization protocol.
class OfflineWorkoutRepository
    implements
        WorkoutRepository,
        WorkoutManagementPort,
        ConfirmedWorkoutCachePort,
        SessionPerformanceCommandPort,
        WorkoutProgressQueryPort {
  OfflineWorkoutRepository({
    required WorkoutRepository remote,
    required SessionPerformanceCommandPort performance,
    required WorkoutCheckpointPort checkpoint,
    required WorkoutProgressQueryPort progress,
    required OfflineDocumentStore store,
    required OfflineIdentity? Function() identity,
    required bool Function() canSynchronize,
    DateTime Function()? now,
    this.retryInterval = const Duration(seconds: 15),
  }) : _remote = remote,
       _performance = performance,
       _checkpoint = checkpoint,
       _progress = progress,
       _store = store,
       _identity = identity,
       _canSynchronize = canSynchronize,
       _now = now ?? DateTime.now;

  final WorkoutRepository _remote;
  final SessionPerformanceCommandPort _performance;
  final WorkoutCheckpointPort _checkpoint;
  final WorkoutProgressQueryPort _progress;
  final OfflineDocumentStore _store;
  final OfflineIdentity? Function() _identity;
  final bool Function() _canSynchronize;
  final DateTime Function() _now;
  final Duration retryInterval;
  final _events = StreamController<OfflineSyncState>.broadcast(sync: true);
  static const _progressTtl = Duration(hours: 24);
  final _progressRequests = <(String, String, int), Future<WorkoutProgress>>{};
  final _progressChanges = StreamController<void>.broadcast();
  Stream<void> get progressInvalidations => _progressChanges.stream;
  OfflineSyncState _state = const OfflineSyncState();
  OfflineSyncState get state => _state;
  Stream<OfflineSyncState> get changes => _events.stream;
  Future<void>? _inFlight;
  bool _syncRequested = false;
  Timer? _timer;
  bool _disposed = false;
  int _revision = 0;
  int _confirmedRoutineRevision = 0;
  int _failures = 0;
  DateTime? _nextAttempt;

  void start() {
    _timer ??= Timer.periodic(retryInterval, (_) {
      if (_state.pending > 0 || _state.phase == OfflineSyncPhase.offline) {
        _kick();
      }
    });
    _kick();
  }

  void accountChanged() {
    _failures = 0;
    _nextAttempt = null;
    _state = OfflineSyncState(revision: ++_revision);
    if (!_disposed) _events.add(_state);
    _kick();
  }

  void _kick() {
    if (_state.phase == OfflineSyncPhase.authenticationRequired ||
        _state.phase == OfflineSyncPhase.conflict) {
      return;
    }
    if (_nextAttempt != null && _now().isBefore(_nextAttempt!)) return;
    if (_disposed || _identity() == null) return;
    if (_inFlight != null) {
      _syncRequested = true;
    } else {
      unawaited(synchronize().catchError((Object _) {}));
    }
  }

  bool _current(String scope) => !_disposed && _identity()?.scope == scope;
  OfflineIdentity _account() =>
      _identity() ??
      (throw const WorkoutException(WorkoutErrorCode.unauthorized));
  void _requireCurrent(String scope) {
    if (!_current(scope)) {
      throw const WorkoutException(WorkoutErrorCode.unauthorized);
    }
  }

  List<Map<String, dynamic>> _list(Map<String, dynamic> d, String key) =>
      (d[key] as List? ?? [])
          .map((v) => Map<String, dynamic>.from(v as Map))
          .toList();

  Future<void> _publish(
    String scope,
    OfflineSyncPhase phase, {
    bool changed = false,
  }) async {
    final document = await _store.read(scope);
    if (!_current(scope)) return;
    if (phase == OfflineSyncPhase.offline) {
      _failures++;
      final factor = 1 << min(_failures - 1, 5);
      final base = min(retryInterval.inMilliseconds * factor, 300000);
      final jitter = Random.secure().nextInt(max(1, base ~/ 4));
      _nextAttempt = _now().add(Duration(milliseconds: base + jitter));
    } else if (phase == OfflineSyncPhase.ready) {
      _failures = 0;
      _nextAttempt = null;
    }
    if (changed) _revision++;
    _state = OfflineSyncState(
      phase: phase,
      pending: _list(document, 'outbox').length,
      revision: _revision,
    );
    _events.add(_state);
  }

  Future<Map<String, dynamic>> _snapshot(String key) async {
    final scope = _account().scope;
    var document = await _store.read(scope);
    _requireCurrent(scope);
    if (document[key] == null) {
      await synchronize();
      _requireCurrent(scope);
      document = await _store.read(scope);
      if (document[key] == null) {
        throw WorkoutException(
          _canSynchronize()
              ? WorkoutErrorCode.network
              : WorkoutErrorCode.unauthorized,
        );
      }
    }
    _requireCurrent(scope);
    return document;
  }

  @override
  Future<List<Workout>> getMyWorkouts({bool? activeOnly}) async {
    final d = await _snapshot('workouts');
    return _list(d, 'workouts')
        .map(WorkoutLocalCodec.readWorkout)
        .where((w) => activeOnly != true || w.status == 'ACTIVE')
        .toList();
  }

  @override
  String? get currentScope => _identity()?.scope;
  @override
  Future<void> cacheConfirmedWorkout(
    Workout workout, {
    required String expectedScope,
  }) async {
    _requireCurrent(expectedScope);
    if (workout.userId != _account().userId || workout.status != 'ACTIVE') {
      throw const WorkoutException(WorkoutErrorCode.forbidden);
    }
    await _commit(expectedScope, (d) {
      _confirmedRoutineRevision++;
      final cached = _list(
        d,
        'workouts',
      ).where((w) => w['id'] != workout.routineId).toList();
      cached.add(WorkoutLocalCodec.workout(workout));
      d['workouts'] = cached;
    });
  }

  @override
  Future<List<WorkoutSession>> getMyWorkoutSessions({bool? activeOnly}) async {
    final d = await _snapshot('sessions');
    return _list(d, 'sessions')
        .map(WorkoutLocalCodec.readSession)
        .where((s) => activeOnly != true || s.isActive)
        .toList();
  }

  Future<String?> confirmedSessionId(
    String id, {
    bool synchronizeIfPending = false,
  }) async {
    final scope = _account().scope;
    Future<String?> resolve() async {
      final snapshot = await _store.read(scope);
      _requireCurrent(scope);
      final pendingFinish = _list(snapshot, 'outbox').any(
        (op) =>
            op['session'] == id &&
            (op['type'] == 'finish' ||
                op['type'] == 'checkpoint' && op['finish'] == true),
      );
      if (pendingFinish) return null;
      final aliases = snapshot['aliases'] as Map?;
      return aliases?[id] as String? ?? (id.startsWith('local-') ? null : id);
    }

    final confirmed = await resolve();
    if (confirmed != null || !synchronizeIfPending) return confirmed;
    await synchronize();
    return resolve();
  }

  /// Assignments affect subscription quotas and remain an online operation.
  @override
  Future<Workout> assign(AssignWorkoutCommand command) async {
    final scope = _account().scope;
    _requireCurrent(scope);
    if (!_canSynchronize()) {
      throw const WorkoutException(WorkoutErrorCode.unauthorized);
    }
    final result = await _remote.assign(command);
    _requireCurrent(scope);
    _kick();
    return result;
  }

  @override
  Future<Workout> updateWorkout(
    String routineId,
    int? version,
    AssignWorkoutCommand command,
  ) async {
    final scope = currentScope;
    final result = await (_remote as WorkoutManagementPort).updateWorkout(
      routineId,
      version,
      command,
    );
    if (scope != null &&
        _current(scope) &&
        result.userId == _account().userId &&
        result.status == 'ACTIVE') {
      await cacheConfirmedWorkout(result, expectedScope: scope);
    }
    return result;
  }

  @override
  Future<void> deleteWorkout(String routineId, int? version) async {
    final scope = currentScope;
    await (_remote as WorkoutManagementPort).deleteWorkout(routineId, version);
    if (scope == null || !_current(scope)) return;
    await _commit(scope, (doc) {
      _confirmedRoutineRevision++;
      doc['workouts'] = _list(
        doc,
        'workouts',
      ).where((routine) => routine['id'] != routineId).toList();
    }, scheduleSync: false);
  }

  String _operationId() {
    final r = Random.secure();
    return List.generate(
      16,
      (_) => r.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<T> _commit<T>(
    String scope,
    T Function(Map<String, dynamic>) change, {
    bool scheduleSync = true,
  }) async {
    try {
      final value = await _store.update(scope, (d) {
        _requireCurrent(scope);
        final value = change(d);
        if (_list(d, 'outbox').length > 2000) {
          throw StateError(
            'Offline outbox capacity reached; synchronize before continuing',
          );
        }
        return value;
      });
      await _publish(scope, _state.phase, changed: true);
      if (scheduleSync) _kick();
      return value;
    } on WorkoutException {
      rethrow;
    } on Object {
      if (_current(scope)) {
        _state = OfflineSyncState(
          phase: OfflineSyncPhase.storageError,
          pending: _state.pending,
          revision: _revision,
        );
        _events.add(_state);
      }
      rethrow;
    }
  }

  @override
  Future<WorkoutSession> startWorkoutSession(
    StartWorkoutSessionCommand command,
  ) async {
    final account = _account();
    final id = _operationId();
    return _commit(account.scope, (d) {
      final workouts = _list(d, 'workouts')
          .map(WorkoutLocalCodec.readWorkout)
          .where((w) => w.routineId == command.routineId)
          .toList();
      if (workouts.isEmpty || workouts.first.status != 'ACTIVE') {
        throw const WorkoutException(WorkoutErrorCode.invalidInput);
      }
      final workout = workouts.first;
      final plans =
          workout.days
              ?.where((p) => p.day.apiValue == command.scheduledDay)
              .toList() ??
          [];
      if (plans.isEmpty) {
        throw const WorkoutException(WorkoutErrorCode.invalidInput);
      }
      final sessions = _list(d, 'sessions');
      final active = sessions
          .map(WorkoutLocalCodec.readSession)
          .where((s) => s.routineId == workout.routineId && s.isActive)
          .toList();
      if (active.isNotEmpty) return active.first;
      final now = _now().toUtc();
      final session = WorkoutSession(
        id: 'local-$id',
        routineId: workout.routineId,
        userId: workout.userId,
        ownerId: account.ownerId,
        scheduledDay: command.scheduledDay,
        status: 'IN_PROGRESS',
        startedAt: now,
        exercises: plans.first.exercises
            .map(
              (e) => WorkoutSessionExercise(
                exerciseId: e.exerciseId,
                plannedSets: e.sets,
                plannedReps: e.reps,
                plannedRestSeconds: e.restSeconds,
                trainingMethodId: e.trainingMethodId,
                seriesTargets: e.seriesTargets,
                methodSettings: e.methodSettings,
              ),
            )
            .toList(),
      );
      final draft = WorkoutLocalCodec.session(session)
        ..['draftStart'] = {
          'id': id,
          'routine': command.routineId,
          'day': command.scheduledDay,
          'startedAt': now.toIso8601String(),
        };
      sessions.add(draft);
      d['sessions'] = sessions;
      return session;
    }, scheduleSync: false);
  }

  @override
  Future<void> recordPerformance(SessionPerformance performance) async {
    final scope = _account().scope;
    await _commit(scope, (d) {
      final sessions = _list(d, 'sessions');
      final session = sessions.firstWhere(
        (s) => s['id'] == performance.sessionId,
        orElse: () =>
            throw const WorkoutException(WorkoutErrorCode.invalidInput),
      );
      final exercises = (session['exercises'] as List).cast<Map>();
      final before = jsonEncode(exercises);
      for (final e in performance.exercises) {
        final matches = exercises
            .where((v) => v['id'] == e.exerciseId)
            .toList();
        if (matches.isEmpty) {
          throw const WorkoutException(WorkoutErrorCode.invalidInput);
        }
        matches.first['recorded'] = e.sets.map(WorkoutLocalCodec.set).toList();
        matches.first['done'] = e.completed;
      }
      if (before == jsonEncode(exercises)) return;
      if (session['status'] == 'COMPLETED') {
        throw const WorkoutException(WorkoutErrorCode.conflict);
      }
      session['draft'] = true;
      d['sessions'] = sessions;
    }, scheduleSync: false);
  }

  @override
  Future<WorkoutSession> pauseWorkoutSession(String sessionId) =>
      _transition(sessionId, false);
  @override
  Future<WorkoutSession> finishWorkoutSession(String sessionId) =>
      _transition(sessionId, true);
  Future<WorkoutSession> _transition(String id, bool finish) {
    final scope = _account().scope;
    return _commit(scope, (d) {
      _moveLegacyDrafts(d);
      final sessions = _list(d, 'sessions');
      final raw = sessions.firstWhere(
        (s) => s['id'] == id,
        orElse: () =>
            throw const WorkoutException(WorkoutErrorCode.invalidInput),
      );
      final desired = finish ? 'COMPLETED' : 'PAUSED';
      if (raw['status'] == 'COMPLETED') {
        if (finish) return WorkoutLocalCodec.readSession(raw);
        throw const WorkoutException(WorkoutErrorCode.conflict);
      }
      if (raw['status'] == desired && raw['draft'] != true) {
        return WorkoutLocalCodec.readSession(raw);
      }
      final occurredAt = _now().toUtc();
      raw['status'] = desired;
      raw.remove('draft');
      if (finish) {
        raw['end'] = occurredAt.toIso8601String();
      }
      final started = DateTime.tryParse(raw['start'] as String? ?? '');
      if (started != null) {
        raw['duration'] = max(0, occurredAt.difference(started).inSeconds);
      }
      d['sessions'] = sessions;
      final session = WorkoutLocalCodec.readSession(raw);
      final queue = _list(d, 'outbox')
        ..add({
          'id': _operationId(),
          'type': 'checkpoint',
          'session': id,
          'occurredAt': occurredAt.toIso8601String(),
          'finish': finish,
          'start': raw['draftStart'],
          'value': WorkoutLocalCodec.performance(
            SessionPerformance(
              sessionId: id,
              exercises: session.exercises
                  .map(
                    (exercise) => ExercisePerformance(
                      exerciseId: exercise.exerciseId,
                      sets: exercise.sets,
                      completed: exercise.isCompleted,
                    ),
                  )
                  .toList(),
            ),
          ),
        });
      d['outbox'] = queue;
      return session;
    });
  }

  /// Una cola anterior puede contener series sin una pausa o finalización.
  /// Esos cambios ya están persistidos en la sesión y pueden seguir como borrador.
  bool _moveLegacyDrafts(Map<String, dynamic> document) {
    final sessions = _list(document, 'sessions');
    final byId = {for (final session in sessions) session['id']: session};
    final closed = <String>{};
    final queue = _list(document, 'outbox');
    final retained = <Map<String, dynamic>>[];
    for (final operation in queue.reversed) {
      final id = operation['session'] as String;
      final type = operation['type'];
      if (type == 'pause' || type == 'finish' || type == 'checkpoint') {
        closed.add(id);
      }
      final session = byId[id];
      if (session != null &&
          !closed.contains(id) &&
          (type == 'start' || type == 'performance')) {
        if (type == 'start') session['draftStart'] = operation;
        if (type == 'performance') session['draft'] = true;
      } else {
        retained.add(operation);
      }
    }
    if (retained.length == queue.length) return false;
    document['outbox'] = retained.reversed.toList();
    document['sessions'] = sessions;
    return true;
  }

  Future<void> synchronize({
    bool retryBlocked = false,
    bool refreshSnapshots = false,
  }) {
    if (_disposed || _identity() == null) return Future.value();
    if (_inFlight case final active?) {
      final scope = _account().scope;
      if (!refreshSnapshots && !retryBlocked) return active;
      return active.then((_) {
        if (_current(scope)) {
          return synchronize(
            retryBlocked: retryBlocked,
            refreshSnapshots: refreshSnapshots,
          );
        }
      });
    }
    final scope = _account().scope;
    final next = _synchronize(scope, retryBlocked, refreshSnapshots);
    _inFlight = next;
    return next.whenComplete(() {
      _inFlight = null;
      final requested = _syncRequested;
      _syncRequested = false;
      if (!_disposed && (requested || _identity()?.scope != scope)) _kick();
    });
  }

  Future<void> _synchronize(
    String scope,
    bool retryBlocked,
    bool refreshSnapshots,
  ) async {
    try {
      var document = await _store.read(scope);
      _requireCurrent(scope);
      if (_moveLegacyDrafts(document)) {
        await _persistDuringSync(scope, _moveLegacyDrafts);
        document = await _store.read(scope);
        _requireCurrent(scope);
      }
      final fetchSnapshots =
          refreshSnapshots ||
          document['workouts'] == null ||
          document['sessions'] == null;
      if (!fetchSnapshots && _list(document, 'outbox').isEmpty) {
        if (_state.phase != OfflineSyncPhase.ready || _state.pending != 0) {
          await _publish(scope, OfflineSyncPhase.ready);
        }
        return;
      }
      if (!_canSynchronize()) {
        await _publish(scope, OfflineSyncPhase.authenticationRequired);
        return;
      }
      await _publish(scope, OfflineSyncPhase.syncing);
      while (_current(scope)) {
        final d = await _store.read(scope);
        final queue = _list(d, 'outbox');
        if (queue.isEmpty) break;
        final op = queue.first;
        if (op['blocked'] != null && !retryBlocked) {
          await _publish(scope, OfflineSyncPhase.conflict);
          return;
        }
        _requireCurrent(scope);
        if (!_canSynchronize()) {
          await _publish(scope, OfflineSyncPhase.authenticationRequired);
          return;
        }
        final aliases = Map<String, dynamic>.from(d['aliases'] as Map? ?? {});
        final localId = op['session'] as String;
        final serverId = aliases[localId] as String? ?? localId;
        WorkoutSession? started;
        String? checkpointId;
        final finished =
            op['type'] == 'finish' ||
            op['type'] == 'checkpoint' && op['finish'] == true;
        try {
          switch (op['type']) {
            case 'start':
              started = await _remote.startWorkoutSession(
                StartWorkoutSessionCommand(
                  routineId: op['routine'] as String,
                  scheduledDay: op['day'] as String,
                  userId: op['user'] as String?,
                  clientRequestId: op['id'] as String,
                  startedAt: DateTime.parse(op['startedAt'] as String),
                ),
              );
            case 'performance':
              await _performance.recordPerformance(
                WorkoutLocalCodec.readPerformance(
                  Map<String, dynamic>.from(op['value'] as Map),
                  serverId,
                ),
              );
            case 'pause':
              await _remote.pauseWorkoutSession(serverId);
            case 'finish':
              if (_remote case TimestampedWorkoutSessionPort timestamped) {
                await timestamped.finishWorkoutSessionAt(
                  serverId,
                  DateTime.parse(op['completedAt'] as String),
                );
              } else {
                await _remote.finishWorkoutSession(serverId);
              }
            case 'checkpoint':
              final start = op['start'] as Map?;
              final needsStart = start != null && !aliases.containsKey(localId);
              checkpointId = await _checkpoint.syncCheckpoint(
                sessionId: needsStart ? null : serverId,
                start: needsStart
                    ? StartWorkoutSessionCommand(
                        routineId: start['routine'] as String,
                        scheduledDay: start['day'] as String,
                        clientRequestId: start['id'] as String,
                        startedAt: DateTime.parse(start['startedAt'] as String),
                      )
                    : null,
                operationId: op['id'] as String,
                occurredAt: DateTime.parse(op['occurredAt'] as String),
                finish: op['finish'] as bool,
                performance: WorkoutLocalCodec.readPerformance(
                  Map<String, dynamic>.from(op['value'] as Map),
                  localId,
                ),
              );
          }
        } on WorkoutException catch (e) {
          if (e.code == WorkoutErrorCode.unauthorized) {
            await _publish(scope, OfflineSyncPhase.authenticationRequired);
          } else if ({
            WorkoutErrorCode.invalidInput,
            WorkoutErrorCode.forbidden,
            WorkoutErrorCode.conflict,
            WorkoutErrorCode.quotaExceeded,
          }.contains(e.code)) {
            await _persistDuringSync(scope, (latest) {
              final q = _list(latest, 'outbox');
              for (final item in q) {
                if (item['id'] == op['id']) item['blocked'] = e.code.name;
              }
              latest['outbox'] = q;
            });
            await _publish(scope, OfflineSyncPhase.conflict);
          } else {
            await _publish(scope, OfflineSyncPhase.offline);
          }
          return;
        } on ProgressException catch (e) {
          if ({
            ProgressError.invalidInput,
            ProgressError.forbidden,
            ProgressError.conflict,
            ProgressError.historyNotAllowed,
          }.contains(e.code)) {
            await _persistDuringSync(scope, (latest) {
              final q = _list(latest, 'outbox');
              for (final item in q) {
                if (item['id'] == op['id']) item['blocked'] = e.code.name;
              }
              latest['outbox'] = q;
            });
            await _publish(scope, OfflineSyncPhase.conflict);
            return;
          }
          await _publish(
            scope,
            e.code == ProgressError.unauthorized
                ? OfflineSyncPhase.authenticationRequired
                : OfflineSyncPhase.offline,
          );
          return;
        }
        // A logout/account switch may happen while the server mutation is in
        // flight. Never acknowledge that operation against a stale scope: the
        // old account must retain its outbox entry and replay it idempotently
        // when that identity returns.
        _requireCurrent(scope);
        await _persistDuringSync(scope, (latest) {
          final newId = checkpointId ?? started?.id;
          if (newId != null && newId != localId) {
            final map = Map<String, dynamic>.from(
              latest['aliases'] as Map? ?? {},
            );
            map[localId] = newId;
            latest['aliases'] = map;
            final sessions = _list(latest, 'sessions');
            for (final session in sessions.where(
              (entry) => entry['id'] == localId,
            )) {
              session.remove('draftStart');
            }
            latest['sessions'] = sessions;
          }
          latest['outbox'] = _list(
            latest,
            'outbox',
          ).where((item) => item['id'] != op['id']).toList();
          if (finished) {
            latest['progressRevision'] = _progressRevision(latest) + 1;
          }
        });
        if (finished && _current(scope)) _progressChanges.add(null);
        await _publish(scope, OfflineSyncPhase.syncing, changed: true);
      }
      _requireCurrent(scope);
      if (!fetchSnapshots) {
        await _publish(scope, OfflineSyncPhase.ready);
        return;
      }
      final routineRevision = _confirmedRoutineRevision;
      final workouts = await _remote.getMyWorkouts(activeOnly: false);
      _requireCurrent(scope);
      final sessions = await _remote.getMyWorkoutSessions(activeOnly: false);
      _requireCurrent(scope);
      var changed = false;
      await _persistDuringSync(scope, (d) {
        final before = jsonEncode([d['workouts'], d['sessions']]);
        final aliases = Map<String, dynamic>.from(d['aliases'] as Map? ?? {});
        final reverse = {for (final e in aliases.entries) e.value: e.key};
        final pending = _list(d, 'outbox').map((op) => op['session']).toSet();
        final local = _list(d, 'sessions');
        final merged = <String, Map<String, dynamic>>{};
        for (final session in sessions) {
          final raw = WorkoutLocalCodec.session(session);
          raw['id'] = reverse[session.id] ?? session.id;
          merged[raw['id'] as String] = raw;
        }
        for (final cached in local) {
          if (pending.contains(cached['id']) ||
              cached['draftStart'] != null ||
              cached['draft'] == true) {
            merged[cached['id'] as String] = cached;
          } else if (merged[cached['id']]
              case final Map<String, dynamic> remote) {
            for (final previous in cached['exercises'] as List) {
              for (final next in remote['exercises'] as List) {
                if (previous['id'] == next['id'] &&
                    jsonEncode(previous['recorded']) ==
                        jsonEncode(next['recorded'])) {
                  next['done'] = previous['done'] ?? false;
                }
              }
            }
          }
        }
        // Una consulta anterior no debe borrar una rutina recién validada por push.
        if (routineRevision == _confirmedRoutineRevision) {
          d['workouts'] = workouts.map(WorkoutLocalCodec.workout).toList();
        }
        d['sessions'] = merged.values.toList();
        changed = before != jsonEncode([d['workouts'], d['sessions']]);
      });
      await _publish(scope, OfflineSyncPhase.ready, changed: changed);
    } on _OfflineStorageFailure {
      if (_current(scope)) {
        _state = OfflineSyncState(
          phase: OfflineSyncPhase.storageError,
          pending: _state.pending,
          revision: _revision,
        );
        _events.add(_state);
      }
    } on WorkoutException catch (error) {
      if (_current(scope)) {
        await _publish(
          scope,
          error.code == WorkoutErrorCode.unauthorized
              ? OfflineSyncPhase.authenticationRequired
              : OfflineSyncPhase.offline,
        );
      }
    } on Object {
      if (_current(scope)) {
        try {
          await _publish(scope, OfflineSyncPhase.offline);
        } on Object {
          _state = OfflineSyncState(
            phase: OfflineSyncPhase.storageError,
            pending: _state.pending,
            revision: _revision,
          );
          if (!_disposed) _events.add(_state);
        }
      }
    }
  }

  @override
  Future<WorkoutProgress> getProgress(ProgressRequest request) async {
    final scope = _account().scope;
    final key = jsonEncode([
      request.from.toIso8601String(),
      request.to.toIso8601String(),
      request.granularity.name,
      request.timeZone,
      request.exerciseId,
    ]);
    final d = await _store.read(scope);
    _requireCurrent(scope);
    final revision = _progressRevision(d);
    final entry = (d['progress'] as Map?)?[key] as Map?;
    final cached = entry == null
        ? null
        : WorkoutLocalCodec.readProgress(
            Map<String, dynamic>.from((entry['result'] as Map?) ?? entry),
          );
    final fetchedAt = DateTime.tryParse(entry?['fetchedAt'] as String? ?? '');
    if (cached != null && fetchedAt != null && entry?['revision'] == revision) {
      final age = _now().difference(fetchedAt);
      if (!age.isNegative && age < _progressTtl) return cached;
    }
    if (!_canSynchronize() && cached != null) return cached;
    final requestKey = (scope, key, revision);
    final pending = _progressRequests.putIfAbsent(
      requestKey,
      () => _refreshProgress(scope, key, revision, request).whenComplete(() {
        _progressRequests.remove(requestKey);
      }),
    );
    try {
      return await pending;
    } on ProgressException catch (error) {
      _requireCurrent(scope);
      if (cached != null && error.code == ProgressError.unavailable) {
        return cached;
      }
      rethrow;
    }
  }

  int _progressRevision(Map<String, dynamic> document) =>
      document['progressRevision'] as int? ?? 0;

  Future<T> _persistDuringSync<T>(
    String scope,
    T Function(Map<String, dynamic>) change,
  ) async {
    try {
      return await _store.update(scope, (document) {
        _requireCurrent(scope);
        return change(document);
      });
    } on Object {
      throw const _OfflineStorageFailure();
    }
  }

  Future<WorkoutProgress> _refreshProgress(
    String scope,
    String key,
    int revision,
    ProgressRequest request,
  ) async {
    _requireCurrent(scope);
    if (!_canSynchronize()) {
      throw const ProgressException(ProgressError.unauthorized);
    }
    try {
      final result = await _progress.getProgress(request);
      _requireCurrent(scope);
      final saved = await _store.update(scope, (d) {
        _requireCurrent(scope);
        if (_progressRevision(d) != revision) return false;
        final cache = Map<String, dynamic>.from(d['progress'] as Map? ?? {});
        cache.remove(key);
        cache[key] = {
          'result': WorkoutLocalCodec.progress(result),
          'fetchedAt': _now().toUtc().toIso8601String(),
          'revision': revision,
        };
        while (cache.length > 12) {
          cache.remove(cache.keys.first);
        }
        d['progress'] = cache;
        return true;
      });
      _requireCurrent(scope);
      return saved ? result : getProgress(request);
    } on ProgressException catch (e) {
      if (e.code == ProgressError.historyNotAllowed) {
        await _store.update(scope, (d) {
          _requireCurrent(scope);
          if (_progressRevision(d) != revision) return;
          final cache = Map<String, dynamic>.from(d['progress'] as Map? ?? {});
          cache.remove(key);
          d['progress'] = cache;
        });
      }
      rethrow;
    }
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_progressChanges.close());
    unawaited(_events.close());
  }
}

class _OfflineStorageFailure implements Exception {
  const _OfflineStorageFailure();
}
