import 'package:gymsas_exercises/gymsas_exercises.dart';

/// Catalog that only knows the bench press, under [exerciseId].
class FakeExerciseNames implements ExerciseCatalogRepository {
  FakeExerciseNames([this.exerciseId = 'bench-press']);

  final String exerciseId;

  @override
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request) async {
    final found = request.search == exerciseId;
    return ExerciseCatalogPage(
      items: [
        if (found)
          ExerciseCatalogItem(
            id: 'mongo-id',
            exerciseId: exerciseId,
            name: const LocalizedValue(en: 'Bench Press', es: 'Press de banca'),
            primaryMuscles: const [],
            secondaryMuscles: const [],
            instructions: const LocalizedStringList(en: [], es: []),
            images: const [],
          ),
      ],
      page: 0,
      size: request.size,
      total: found ? 1 : 0,
      totalPages: found ? 1 : 0,
    );
  }

  @override
  Future<ExerciseCatalogItem> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
  }) => throw UnimplementedError();
}
