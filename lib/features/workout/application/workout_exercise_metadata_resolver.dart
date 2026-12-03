import 'package:flutter/foundation.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';

import '../domain/workout_exercise_metadata.dart';

class WorkoutExerciseMetadataResolver {
  WorkoutExerciseMetadataResolver({
    required GetExercisesUseCase getExercisesUseCase,
    String? exerciseImageBaseUrl,
  }) : _getExercisesUseCase = getExercisesUseCase,
       _exerciseImageBaseUrl = _normalizeImageBaseUrl(exerciseImageBaseUrl);

  final GetExercisesUseCase _getExercisesUseCase;
  final Uri? _exerciseImageBaseUrl;

  final Map<String, WorkoutExerciseMetadata> _cache = {};
  int _generation = 0;
  void clear() {
    _generation++;
    _cache.clear();
  }

  Future<Map<String, WorkoutExerciseMetadata>> resolve(
    Set<String> exerciseIds, {
    bool refresh = false,
  }) async {
    final idsByKey = _idsByNormalizedKey(exerciseIds);
    final ids = idsByKey.keys.toSet();
    if (ids.isEmpty) {
      return const {};
    }

    if (refresh) {
      _generation++;
      for (final id in ids) {
        _cache.remove(id);
      }
    }
    final generation = _generation;

    final missingIds = ids
        .where((id) => !_cache.containsKey(id))
        .toList(growable: false);
    await Future.wait(
      missingIds.map(
        (id) => _loadMetadataById(
          cacheKey: id,
          queryId: idsByKey[id]!,
          generation: generation,
        ),
      ),
      eagerError: false,
    );

    final found = <String, WorkoutExerciseMetadata>{};
    for (final id in ids) {
      final value = _cache[id];
      if (value != null) {
        found[id] = value;
      }
    }
    return found;
  }

  Map<String, String> _idsByNormalizedKey(Set<String> raw) {
    final result = <String, String>{};
    for (final value in raw) {
      final original = value.trim();
      if (original.isEmpty) continue;
      result.putIfAbsent(original.toLowerCase(), () => original);
    }
    return result;
  }

  Future<void> _loadMetadataById({
    required String cacheKey,
    required String queryId,
    required int generation,
  }) async {
    try {
      final query = await _getExercisesUseCase(
        ExerciseCatalogRequest(search: queryId, size: 10, page: 0),
      );

      final matches = query.items
          .where(
            (item) =>
                (item.exerciseId.trim().toLowerCase() == cacheKey) ||
                (item.id.trim().toLowerCase() == cacheKey),
          )
          .toList(growable: false);
      if (matches.isEmpty) {
        _debugMetadata(queryId, found: false, hasYoutubeUrl: false);
        return;
      }
      if (generation != _generation) return;

      final matched = matches.first;
      _debugMetadata(
        queryId,
        found: true,
        hasYoutubeUrl: matched.youtubeUrl?.trim().isNotEmpty == true,
      );

      _cache[cacheKey] = WorkoutExerciseMetadata(
        exerciseId: cacheKey,
        displayName: _localizedName(matched),
        notes: _firstNote(matched),
        imageUrl: _firstImage(matched),
        youtubeUrl: matched.youtubeUrl,
        force: _normalizedMetadataField(matched.force),
        level: _normalizedMetadataField(matched.level),
        mechanic: _normalizedMetadataField(matched.mechanic),
        equipment: _normalizedMetadataField(matched.equipment),
        category: _normalizedMetadataField(matched.category),
        primaryMuscles: _nonEmptyValues(matched.primaryMuscles),
        secondaryMuscles: _nonEmptyValues(matched.secondaryMuscles),
        instructions: _instructions(matched),
      );
    } on Object catch (error) {
      _debugMetadataError(queryId, error);
      // Resolver intentionally fails open: if catalog fails, the workout flow should continue.
      return;
    }
  }

  void _debugMetadata(
    String exerciseId, {
    required bool found,
    required bool hasYoutubeUrl,
  }) {
    if (!kDebugMode) return;
    debugPrint(
      '[gymsas.workout] exercise_metadata exerciseId=$exerciseId '
      'found=$found hasYoutubeUrl=$hasYoutubeUrl',
    );
  }

  void _debugMetadataError(String exerciseId, Object error) {
    if (!kDebugMode) return;
    debugPrint(
      '[gymsas.workout] exercise_metadata_failed exerciseId=$exerciseId '
      'errorType=${error.runtimeType}',
    );
  }

  String? _localizedName(ExerciseCatalogItem item) {
    if (item.name.es?.trim().isNotEmpty == true) return item.name.es;
    if (item.name.en?.trim().isNotEmpty == true) return item.name.en;
    return null;
  }

  String? _firstNote(ExerciseCatalogItem item) {
    final first = item.instructions.resolve('es');
    if (first.isNotEmpty) return first.first;
    final fallback = item.instructions.resolve('en');
    return fallback.isNotEmpty ? fallback.first : null;
  }

  List<String> _instructions(ExerciseCatalogItem item) {
    return _nonEmptyValues(
      item.instructions.resolve('es').isNotEmpty
          ? item.instructions.resolve('es')
          : item.instructions.resolve('en'),
    );
  }

  List<String> _nonEmptyValues(List<String> values) =>
      values.where((value) => value.trim().isNotEmpty).toList(growable: false);

  String? _normalizedMetadataField(String? value) {
    final normalized = value?.trim();
    return normalized == null || normalized.isEmpty ? null : normalized;
  }

  String? _firstImage(ExerciseCatalogItem item) {
    if (item.images.isEmpty) return null;

    final first = item.images.first.trim();
    if (first.isEmpty) return null;

    final isAbsoluteHttp =
        first.startsWith('http://') || first.startsWith('https://');
    if (isAbsoluteHttp) {
      return first;
    }

    if (_exerciseImageBaseUrl == null) {
      return null;
    }

    final normalizedPath = first.startsWith('/') ? first : '/$first';
    return _exerciseImageBaseUrl.resolve(normalizedPath).toString();
  }

  static Uri? _normalizeImageBaseUrl(String? raw) {
    if (raw == null) {
      return null;
    }
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    final parsed = Uri.tryParse(trimmed);
    if (parsed == null || !parsed.hasScheme || !parsed.hasAuthority) {
      return null;
    }

    final path = parsed.path;
    if (path.endsWith('/graphql')) {
      final withoutGraphQl = path.substring(0, path.length - '/graphql'.length);
      return parsed.replace(
        path: withoutGraphQl.isEmpty ? '/' : withoutGraphQl,
      );
    }

    return parsed;
  }
}
