import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/workout/application/workout_exercise_metadata_resolver.dart';
import 'package:gymsas_exercises/gymsas_exercises.dart';

void main() {
  test('revalida un video agregado después de cargar la rutina', () async {
    final repository = _ExerciseRepository();
    final resolver = WorkoutExerciseMetadataResolver(
      getExercisesUseCase: GetExercisesUseCase(repository),
    );

    final initial = await resolver.resolve({'bench-press'});
    expect(initial['bench-press']?.youtubeUrl, isNull);

    repository.youtubeUrl = 'https://youtu.be/abcdefghijk';
    final cached = await resolver.resolve({'bench-press'});
    expect(cached['bench-press']?.youtubeUrl, isNull);

    final refreshed = await resolver.resolve({'bench-press'}, refresh: true);
    expect(refreshed['bench-press']?.youtubeUrl, repository.youtubeUrl);
    expect(repository.requests, 2);
  });

  test('conserva el ID original al consultar videos por tenant', () async {
    final repository = _ExerciseRepository(
      expectedSearch: '3_4_Sit-Up',
      exerciseId: '3_4_Sit-Up',
    )..youtubeUrl = 'https://youtu.be/abcdefghijk';
    final resolver = WorkoutExerciseMetadataResolver(
      getExercisesUseCase: GetExercisesUseCase(repository),
    );

    final result = await resolver.resolve({'3_4_Sit-Up'});

    expect(repository.lastSearch, '3_4_Sit-Up');
    expect(result['3_4_sit-up']?.youtubeUrl, repository.youtubeUrl);
  });
}

class _ExerciseRepository implements ExerciseCatalogRepository {
  _ExerciseRepository({this.expectedSearch, this.exerciseId = 'bench-press'});

  final String? expectedSearch;
  final String exerciseId;
  String? youtubeUrl;
  int requests = 0;
  String? lastSearch;

  @override
  Future<ExerciseCatalogPage> getPage(ExerciseCatalogRequest request) async {
    requests++;
    lastSearch = request.search;
    if (expectedSearch != null && request.search != expectedSearch) {
      return ExerciseCatalogPage(
        items: const [],
        page: 0,
        size: request.size,
        total: 0,
        totalPages: 0,
      );
    }
    return ExerciseCatalogPage(
      items: [
        ExerciseCatalogItem(
          id: 'mongo-id',
          exerciseId: exerciseId,
          name: const LocalizedValue(en: 'Bench Press', es: 'Press de banca'),
          primaryMuscles: const ['chest'],
          secondaryMuscles: const [],
          instructions: const LocalizedStringList(
            en: ['Press the bar.'],
            es: ['Empuja la barra.'],
          ),
          images: const [],
          youtubeUrl: youtubeUrl,
        ),
      ],
      page: 0,
      size: request.size,
      total: 1,
      totalPages: 1,
    );
  }

  @override
  Future<ExerciseCatalogItem> updateVideo({
    required String exerciseId,
    required String? youtubeUrl,
  }) {
    throw UnimplementedError();
  }
}
