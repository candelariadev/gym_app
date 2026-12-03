import '../entities/exercise_catalog_item.dart';
import '../entities/exercise_catalog_page.dart';
import '../entities/exercise_catalog_request.dart';

abstract interface class ExerciseCatalogRepository {
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request);

  Future<ExerciseCatalogItem> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
  });
}
