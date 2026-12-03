import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_offline/gymsas_offline.dart';

import '../../domain/ports/workout_wallpaper_access.dart';
import '../../domain/workout_error.dart';
import '../mappers/workout_error_mapper.dart';
import '../offline/offline_workout_repository.dart';

class GraphQlWorkoutWallpaperAccess implements WorkoutWallpaperAccess {
  GraphQlWorkoutWallpaperAccess(
    this._client,
    this._accessToken, {
    OfflineIdentity? Function()? identity,
    OfflineWorkoutRepository? offline,
  }) : _identity = identity,
       _offline = offline;

  final GraphQlClient _client;
  final String? Function() _accessToken;
  final OfflineIdentity? Function()? _identity;
  final OfflineWorkoutRepository? _offline;

  static const _fields = 'limit used remaining resetsAt authorized';
  static const _status =
      'query MyWorkoutWallpaperQuota(\$sessionId: ID) { '
      'myWorkoutWallpaperQuota(sessionId: \$sessionId) { $_fields } }';
  static const _authorize =
      'mutation AuthorizeWorkoutWallpaper(\$sessionId: ID!) { '
      'authorizeWorkoutWallpaper(sessionId: \$sessionId) { $_fields } }';

  @override
  Future<WorkoutWallpaperQuota> status(String sessionId) =>
      _request(sessionId, authorize: false);

  @override
  Future<WorkoutWallpaperQuota> authorize(String sessionId) =>
      _request(sessionId, authorize: true);

  Future<WorkoutWallpaperQuota> _request(
    String sessionId, {
    required bool authorize,
  }) async {
    final scope = _identity?.call()?.scope;
    try {
      final offline = _offline;
      final confirmed = offline == null
          ? sessionId
          : await offline.confirmedSessionId(
              sessionId,
              synchronizeIfPending: authorize,
            );
      _requireCurrent(scope);
      if (authorize && confirmed == null) {
        throw const WorkoutException(WorkoutErrorCode.conflict);
      }
      final token = _accessToken();
      if (token == null || token.isEmpty) {
        throw const WorkoutException(WorkoutErrorCode.unauthorized);
      }

      final data = await _client.execute(
        document: authorize ? _authorize : _status,
        variables: {'sessionId': ?confirmed},
        accessToken: token,
      );
      _requireCurrent(scope);
      final field = authorize
          ? 'authorizeWorkoutWallpaper'
          : 'myWorkoutWallpaperQuota';
      final quota = data[field] as Map<String, dynamic>;
      return WorkoutWallpaperQuota(
        limit: quota['limit'] as int,
        used: quota['used'] as int,
        remaining: quota['remaining'] as int,
        resetsAt: DateTime.parse(quota['resetsAt'] as String),
        authorized: quota['authorized'] as bool,
      );
    } on Object catch (error) {
      throw const WorkoutErrorMapper().from(error);
    }
  }

  void _requireCurrent(String? scope) {
    if (_identity != null && (scope == null || _identity()?.scope != scope)) {
      throw const WorkoutException(WorkoutErrorCode.unauthorized);
    }
  }
}
