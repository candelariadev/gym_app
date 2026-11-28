import 'package:gymsas_api_client/gymsas_api_client.dart';

import '../../domain/entities/exercise_catalog_request.dart';
import '../dto/exercise_catalog_dto.dart';

class ExerciseGraphQlDataSource {
  const ExerciseGraphQlDataSource(this._client);

  static const document = r'''
    query Exercises(
      $search: String
      $level: String
      $category: String
      $equipment: String
      $muscle: String
      $page: Int
      $size: Int
    ) {
      exercises(
        search: $search
        level: $level
        category: $category
        equipment: $equipment
        muscle: $muscle
        page: $page
        size: $size
      ) {
        content {
          id
          exerciseId
          name { en es }
          force
          level
          mechanic
          equipment
          primaryMuscles
          secondaryMuscles
          instructions { en es }
          category
          images
          youtubeUrl
        }
        page
        size
        total
        totalPages
      }
    }
  ''';

  // Transitional contract for a rolling local/deployment upgrade. It keeps
  // the catalog usable while an older BFF instance is being replaced; video
  // editing remains unavailable until the new schema is active.
  static const legacyDocument = r'''
    query Exercises(
      $search: String
      $level: String
      $category: String
      $equipment: String
      $muscle: String
      $page: Int
      $size: Int
    ) {
      exercises(
        search: $search
        level: $level
        category: $category
        equipment: $equipment
        muscle: $muscle
        page: $page
        size: $size
      ) {
        content {
          id
          exerciseId
          name { en es }
          force
          level
          mechanic
          equipment
          primaryMuscles
          secondaryMuscles
          instructions { en es }
          category
          images
        }
        page
        size
        total
        totalPages
      }
    }
  ''';

  final GraphQlClient _client;

  static const updateVideoDocument = r'''
    mutation UpdateExerciseVideo($input: ExerciseVideoInput!) {
      updateExerciseVideo(input: $input) {
        id
        exerciseId
        name { en es }
        force
        level
        mechanic
        equipment
        primaryMuscles
        secondaryMuscles
        instructions { en es }
        category
        images
        youtubeUrl
      }
    }
  ''';

  Future<ExerciseCatalogPageDto> getPage({
    required ExerciseCatalogRequest request,
    required String accessToken,
  }) async {
    final variables = {
      'search': request.search,
      'level': request.level,
      'category': request.category,
      'equipment': request.equipment,
      'muscle': request.muscle,
      'page': request.page,
      'size': request.size,
    };
    late Map<String, dynamic> data;
    try {
      data = await _client.execute(
        document: document,
        accessToken: accessToken,
        variables: variables,
      );
    } on GraphQlException catch (error) {
      if (!_isMissingYoutubeField(error)) rethrow;
      data = await _client.execute(
        document: legacyDocument,
        accessToken: accessToken,
        variables: variables,
      );
    }
    final rawPage = data['exercises'];
    if (rawPage is! Map<String, dynamic>) {
      throw const FormatException('exercises');
    }
    return ExerciseCatalogPageDto.fromJson(rawPage);
  }

  bool _isMissingYoutubeField(GraphQlException error) => error.errors.any(
    (item) =>
        item.message.contains('youtubeUrl') &&
        (item.message.contains('undefined') ||
            item.message.contains('FieldUndefined')),
  );

  Future<ExerciseCatalogItemDto> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
    required String accessToken,
  }) async {
    final data = await _client.execute(
      document: updateVideoDocument,
      accessToken: accessToken,
      variables: {
        'input': {'exerciseId': exerciseId, 'youtubeUrl': youtubeUrl},
      },
    );
    final raw = data['updateExerciseVideo'];
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('updateExerciseVideo');
    }
    return ExerciseCatalogItemDto.fromJson(raw);
  }
}
