import '../domain/entities/exercise_catalog_item.dart';
import '../domain/ports/exercise_catalog_repository.dart';

class UpdateExerciseVideoUseCase {
  const UpdateExerciseVideoUseCase(this._repository);

  final ExerciseCatalogRepository _repository;

  Future<ExerciseCatalogItem> call({
    required String exerciseId,
    required String? youtubeUrl,
  }) {
    final normalizedId = exerciseId.trim();
    if (normalizedId.isEmpty) {
      throw const FormatException('exerciseId');
    }
    final normalizedUrl = youtubeUrl?.trim();
    return _repository.updateVideo(
      exerciseId: normalizedId,
      youtubeUrl: normalizedUrl == null || normalizedUrl.isEmpty
          ? null
          : normalizedUrl,
    );
  }
}
