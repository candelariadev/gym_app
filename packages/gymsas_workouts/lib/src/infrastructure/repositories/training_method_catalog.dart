import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_offline/gymsas_offline.dart';

import '../../domain/entities/training_load_formula.dart';
import '../../domain/entities/training_method.dart';

class GraphQlTrainingMethodCatalog {
  GraphQlTrainingMethodCatalog(
    this._client,
    this._accessToken, {
    required String? Function() accountScope,
    OfflineDocumentStore? store,
  }) : _accountScope = accountScope,
       _store = store;

  final GraphQlClient _client;
  final String? Function() _accessToken;
  final String? Function() _accountScope;
  final OfflineDocumentStore? _store;

  String? _scope;
  int _generation = 0;
  int _revision = 0;
  Future<List<TrainingMethod>>? _pending;
  DateTime? _expiresAt;

  static const _previousDocument = '''
    query TrainingMethods {
      trainingMethods { id name { es en } description { es en } }
    }
  ''';
  static const _document = '''
    query TrainingMethods {
      trainingMethods {
        id version origin name { es en } description { es en } methodology { es en } loadFormula
      }
    }
  ''';
  static final _documentWithoutFormula = _document.replaceFirst(
    ' loadFormula',
    '',
  );

  void accountChanged() {
    _generation++;
    _scope = null;
    _invalidate();
  }

  Future<List<TrainingMethod>> load() {
    final scope = _accountScope();
    final generation = _generation;
    final revision = _revision;
    if (scope == null) return _fetch(scope, generation, revision);

    final pending = _pending;
    final expiresAt = _expiresAt;
    if (_scope == scope &&
        pending != null &&
        (expiresAt == null || DateTime.now().isBefore(expiresAt))) {
      return pending;
    }

    _scope = scope;
    _expiresAt = null;
    return _pending = _fetch(scope, generation, revision).then(
      (methods) {
        if (_isCurrent(scope, generation) && _revision == revision) {
          _expiresAt = DateTime.now().add(const Duration(minutes: 1));
        }
        return methods;
      },
      onError: (Object error, StackTrace stack) {
        if (_isCurrent(scope, generation) && _revision == revision) {
          _pending = null;
        }
        Error.throwWithStackTrace(error, stack);
      },
    );
  }

  Future<TrainingMethod> save(
    TrainingMethodDraft draft, {
    TrainingMethod? original,
  }) async {
    final scope = _accountScope();
    final generation = _generation;
    final token = _accessToken();
    if (scope == null || token == null || token.isEmpty) {
      throw const ApiClientException(
        ApiClientErrorCode.server,
        statusCode: 401,
      );
    }

    const fields =
        'id version origin name { es en } description { es en } methodology { es en }';
    final updating = original != null;
    final field = updating ? 'updateTrainingMethod' : 'createTrainingMethod';
    final document = updating
        ? 'mutation UpdateTrainingMethod(\$id: ID!, \$version: Int, \$input: TrainingMethodInput!) { updateTrainingMethod(id: \$id, version: \$version, input: \$input) { $fields } }'
        : 'mutation CreateTrainingMethod(\$input: TrainingMethodInput!) { createTrainingMethod(input: \$input) { $fields } }';
    final Map<String, dynamic> result;
    try {
      result = await _client.execute(
        document: document,
        accessToken: token,
        variables: {
          if (original != null) ...{
            'id': original.id,
            'version': original.version,
          },
          'input': {
            'name': {'es': draft.es.name, 'en': draft.en.name},
            'description': {
              'es': draft.es.description,
              'en': draft.en.description,
            },
            'methodology': {
              'es': draft.es.methodology,
              'en': draft.en.methodology,
            },
          },
        },
      );
    } on GraphQlException catch (error) {
      if (_isCurrent(scope, generation) &&
          error.errors.any((item) => item.extensions['httpStatus'] == 409)) {
        _invalidate();
      }
      rethrow;
    }
    _requireCurrent(scope, generation);
    final saved = result[field] as Map<String, dynamic>;
    final method = _readMethod(saved);
    _invalidate();
    final store = _store;
    if (store != null) {
      try {
        await store.update('training-methods-v2:$scope', (document) {
          _requireCurrent(scope, generation);
          final previous = document['methods'];
          if (previous is List) {
            document['methods'] = [
              ...previous.where((entry) => (entry as Map)['id'] != method.id),
              saved,
            ];
          }
        });
      } on Object {
        // The server has confirmed the edit even if the offline cache could not be updated.
      }
    }
    _requireCurrent(scope, generation);
    return method;
  }

  void _invalidate() {
    _revision++;
    _pending = null;
    _expiresAt = null;
  }

  Future<List<TrainingMethod>> _fetch(
    String? scope,
    int generation,
    int revision,
  ) async {
    final token = _accessToken();
    if (token == null || token.isEmpty) {
      throw const ApiClientException(
        ApiClientErrorCode.server,
        statusCode: 401,
      );
    }
    final store = _store;
    final cacheKey = store == null || scope == null
        ? null
        : 'training-methods-v2:$scope';
    final List<dynamic> raw;
    try {
      raw =
          (await _loadDocument(token, scope, generation))['trainingMethods']
              as List;
    } on ApiClientException catch (error) {
      _requireCurrent(scope, generation);
      if (store == null || cacheKey == null || !_isOfflineFailure(error)) {
        rethrow;
      }
      final cached = (await store.read(cacheKey))['methods'];
      _requireCurrent(scope, generation);
      if (cached is! List) rethrow;
      return _parse(cached);
    }

    _requireCurrent(scope, generation);
    final methods = _parse(raw);
    if (store != null && cacheKey != null) {
      await store.update(cacheKey, (document) {
        _requireCurrent(scope, generation);
        if (_revision == revision) document['methods'] = raw;
      });
      _requireCurrent(scope, generation);
    }
    return methods;
  }

  Future<Map<String, dynamic>> _loadDocument(
    String token,
    String? scope,
    int generation, {
    bool withFormula = true,
  }) async {
    try {
      return await _client.execute(
        document: withFormula ? _document : _documentWithoutFormula,
        accessToken: token,
      );
    } on GraphQlException catch (error) {
      final validationErrors = error.errors.where(
        (entry) => entry.extensions['classification'] == 'ValidationError',
      );
      _requireCurrent(scope, generation);
      if (withFormula &&
          validationErrors.any(
            (entry) => entry.message.contains('loadFormula'),
          )) {
        return _loadDocument(token, scope, generation, withFormula: false);
      }
      if (validationErrors.any(
        (entry) =>
            entry.message.contains('methodology') ||
            entry.message.contains('version') ||
            entry.message.contains('origin'),
      )) {
        return _client.execute(document: _previousDocument, accessToken: token);
      }
      rethrow;
    }
  }

  bool _isCurrent(String? scope, int generation) =>
      _generation == generation && _accountScope() == scope;

  void _requireCurrent(String? scope, int generation) {
    if (!_isCurrent(scope, generation)) {
      throw const ApiClientException(ApiClientErrorCode.network);
    }
  }

  static bool _isOfflineFailure(ApiClientException error) =>
      error.code == ApiClientErrorCode.network ||
      error.code == ApiClientErrorCode.timeout ||
      (error.statusCode ?? 0) >= 500;

  static List<TrainingMethod> _parse(List<dynamic> raw) =>
      List<TrainingMethod>.unmodifiable(
        raw.cast<Map<String, dynamic>>().map(_readMethod),
      );

  static TrainingMethod _readMethod(Map<String, dynamic> item) {
    final name = item['name'] as Map<String, dynamic>;
    final description = item['description'] as Map<String, dynamic>;
    final methodology = item['methodology'] as Map<String, dynamic>?;
    final id = item['id'] as String;
    final origin = switch (item['origin']) {
      'BASE' => TrainingMethodOrigin.base,
      'CUSTOMIZED' => TrainingMethodOrigin.customized,
      'CUSTOM' => TrainingMethodOrigin.custom,
      _ => TrainingMethodOrigin.unknown,
    };
    return TrainingMethod(
      id: id,
      nameEs: name['es'] as String,
      nameEn: name['en'] as String,
      descriptionEs: description['es'] as String,
      descriptionEn: description['en'] as String,
      methodologyEs: methodology?['es'] as String?,
      methodologyEn: methodology?['en'] as String?,
      version: item['version'] as int?,
      origin: origin,
      loadFormula: origin == TrainingMethodOrigin.base
          ? _readFormula(item, id)
          : null,
    );
  }

  static TrainingLoadFormula? _readFormula(
    Map<String, dynamic> item,
    String id,
  ) {
    // Older servers and their cached catalogs already supported ramping.
    if (!item.containsKey('loadFormula') && id == 'ramping') {
      return TrainingLoadFormula.linearAscending;
    }
    return TrainingLoadFormula.fromCode(item['loadFormula']);
  }
}
