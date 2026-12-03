import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_exercises/src/domain/entities/exercise_catalog_request.dart';
import 'package:gymsas_exercises/src/infrastructure/datasources/exercise_graphql_data_source.dart';
import 'package:test/test.dart';

void main() {
  test('envia search, filtros, paginacion y bearer token', () async {
    final client = _FakeGraphQlClient({
      'exercises': {
        'content': [
          {
            'id': 'mongo-id',
            'exerciseId': 'bench-press',
            'name': {'en': 'Bench Press', 'es': 'Press de banca'},
            'force': 'push',
            'level': 'intermediate',
            'mechanic': 'compound',
            'equipment': 'barbell',
            'primaryMuscles': ['chest'],
            'secondaryMuscles': ['triceps'],
            'instructions': {
              'en': ['Press'],
              'es': ['Empuja'],
            },
            'category': 'strength',
            'images': <String>[],
          },
        ],
        'page': 1,
        'size': 20,
        'total': 22,
        'totalPages': 2,
      },
    });
    final dataSource = ExerciseGraphQlDataSource(client);

    final page = await dataSource.getPage(
      request: const ExerciseCatalogRequest(
        search: 'press',
        equipment: 'barbell',
        page: 1,
      ),
      accessToken: 'access-token',
    );

    expect(client.accessToken, 'access-token');
    expect(client.variables?['search'], 'press');
    expect(client.variables?['equipment'], 'barbell');
    expect(client.variables?['page'], 1);
    expect(client.document, contains(r'$search: String'));
    expect(page.toDomain().items.single.name.resolve('es'), 'Press de banca');
    expect(page.toDomain().hasNextPage, isFalse);
  });

  test('actualiza el video con la identidad del bearer token', () async {
    const url = 'https://www.youtube.com/watch?v=abcdefghijk';
    final client = _FakeGraphQlClient({
      'updateExerciseVideo': {
        'id': 'mongo-id',
        'exerciseId': 'bench-press',
        'name': {'en': 'Bench Press', 'es': 'Press de banca'},
        'primaryMuscles': ['chest'],
        'secondaryMuscles': <String>[],
        'instructions': <String, dynamic>{},
        'images': <String>[],
        'youtubeUrl': url,
      },
    });
    final dataSource = ExerciseGraphQlDataSource(client);

    final item = await dataSource.updateVideo(
      exerciseId: 'bench-press',
      youtubeUrl: url,
      accessToken: 'trainer-token',
    );

    expect(client.accessToken, 'trainer-token');
    expect(client.document, contains('mutation UpdateExerciseVideo'));
    expect(client.variables, {
      'input': {'exerciseId': 'bench-press', 'youtubeUrl': url},
    });
    expect(item.toDomain().youtubeUrl, url);
  });

  test('reintenta el catalogo sin youtubeUrl ante un BFF anterior', () async {
    final client = _LegacySchemaGraphQlClient();
    final dataSource = ExerciseGraphQlDataSource(client);

    final page = await dataSource.getPage(
      request: const ExerciseCatalogRequest(page: 0, size: 20),
      accessToken: 'access-token',
    );

    expect(client.documents, hasLength(2));
    expect(client.documents.first, contains('youtubeUrl'));
    expect(client.documents.last, isNot(contains('youtubeUrl')));
    expect(page.toDomain().items.single.exerciseId, 'bench-press');
    expect(page.toDomain().items.single.youtubeUrl, isNull);
  });
}

class _FakeGraphQlClient implements GraphQlClient {
  _FakeGraphQlClient(this.response);

  final Map<String, dynamic> response;
  String? document;
  Map<String, dynamic>? variables;
  String? accessToken;

  @override
  void close() {}

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    this.document = document;
    this.variables = variables;
    this.accessToken = accessToken;
    return response;
  }
}

class _LegacySchemaGraphQlClient implements GraphQlClient {
  final List<String> documents = [];

  @override
  void close() {}

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    documents.add(document);
    if (document.contains('youtubeUrl')) {
      throw const GraphQlException([
        GraphQlError(
          message:
              "Validation error (FieldUndefined@[exercises/content/youtubeUrl]) : Field 'youtubeUrl' in type 'Exercise' is undefined",
          extensions: {'classification': 'ValidationError'},
        ),
      ]);
    }
    return {
      'exercises': {
        'content': [
          {
            'id': 'mongo-id',
            'exerciseId': 'bench-press',
            'name': {'en': 'Bench Press', 'es': 'Press de banca'},
            'primaryMuscles': ['chest'],
            'secondaryMuscles': <String>[],
            'instructions': <String, dynamic>{},
            'images': <String>[],
          },
        ],
        'page': 0,
        'size': 20,
        'total': 1,
        'totalPages': 1,
      },
    };
  }
}
