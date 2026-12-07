import 'dart:async';
import 'dart:io';

import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_offline/gymsas_offline_native.dart';
import 'package:gymsas_workouts/gymsas_workouts.dart';
import 'package:gymsas_workouts/src/infrastructure/repositories/training_method_catalog.dart';
import 'package:test/test.dart';

void main() {
  test('sends bilingual changes with the expected catalog version', () async {
    final client = _Client((document) async {
      if (!document.startsWith('mutation')) return _response('custom_a');
      final saved =
          (_response('custom_a')['trainingMethods'] as List).single as Map;
      return {
        'updateTrainingMethod': <String, dynamic>{...saved, 'version': 2},
      };
    });
    final catalog = GraphQlTrainingMethodCatalog(
      client,
      () => 'fixture',
      accountScope: () => 'gym-a',
    );
    final original = (await catalog.load()).single;
    expect(original.origin, TrainingMethodOrigin.custom);
    final saved = await catalog.save(
      const TrainingMethodDraft(
        es: (
          name: 'Método',
          description: 'Pausa.',
          methodology: 'Haz una pausa.',
        ),
        en: (
          name: 'Method',
          description: 'Rest.',
          methodology: 'Take a break.',
        ),
      ),
      original: original,
    );
    expect(client.variables, {
      'id': 'custom_a',
      'version': 1,
      'input': {
        'name': {'es': 'Método', 'en': 'Method'},
        'description': {'es': 'Pausa.', 'en': 'Rest.'},
        'methodology': {'es': 'Haz una pausa.', 'en': 'Take a break.'},
      },
    });
    expect(saved.version, 2);
    expect(saved.origin, TrainingMethodOrigin.custom);
    await catalog.load();
    expect(client.requests, 3);
  });

  test('reads formula metadata only for a global method', () async {
    final item =
        (_response('ramping')['trainingMethods'] as List).single as Map;
    for (final entry in <(String, String?, TrainingLoadFormula?)>[
      ('BASE', 'LINEAR_ASCENDING', TrainingLoadFormula.linearAscending),
      ('BASE', null, null),
      ('CUSTOMIZED', 'LINEAR_ASCENDING', null),
    ]) {
      final (origin, formulaId, expected) = entry;
      final client = _Client((document) async {
        expect(document, contains('loadFormula'));
        return {
          'trainingMethods': [
            <String, dynamic>{
              ...item,
              'origin': origin,
              'loadFormula': formulaId,
            },
          ],
        };
      });
      final catalog = GraphQlTrainingMethodCatalog(
        client,
        () => 'fixture',
        accountScope: () => 'gym-a',
      );
      expect((await catalog.load()).single.loadFormula, expected);
    }
  });

  test('recovers the downloaded catalog only for its own account', () async {
    final directory = await Directory.systemTemp.createTemp(
      'training-catalog-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final key = List.generate(32, (index) => index);
    OfflineDocumentStore openStore() => SerializedOfflineDocumentStore(
      EncryptedFileOfflineValueStorage(directory, key),
    );
    var scope = 'backend:gym-a:coach';
    final client = _Client((_) async => _response('custom_a'));
    final catalog = GraphQlTrainingMethodCatalog(
      client,
      () => 'fixture',
      accountScope: () => scope,
      store: openStore(),
    );

    expect((await catalog.load()).single.id, 'custom_a');
    expect(
      (await catalog.load()).single.methodology('es'),
      'Pausa y continúa.',
    );
    expect(client.requests, 1);

    final offline = GraphQlTrainingMethodCatalog(
      _Client(
        (_) async => throw const ApiClientException(ApiClientErrorCode.network),
      ),
      () => 'fixture',
      accountScope: () => scope,
      store: openStore(),
    );
    final offlineMethod = (await offline.load()).single;
    expect(offlineMethod.id, 'custom_a');
    expect(offlineMethod.origin, TrainingMethodOrigin.custom);
    scope = 'backend:gym-b:coach';
    offline.accountChanged();
    await expectLater(offline.load(), throwsA(isA<ApiClientException>()));
  });

  test(
    'discards a late response after a gym switch, even if the user switches back',
    () async {
      final delayed = Completer<Map<String, dynamic>>();
      var scope = 'gym-a';
      final client = _Client((_) => delayed.future);
      final catalog = GraphQlTrainingMethodCatalog(
        client,
        () => 'fixture',
        accountScope: () => scope,
      );
      final pending = catalog.load();
      final result = expectLater(pending, throwsA(isA<ApiClientException>()));
      scope = 'gym-b';
      catalog.accountChanged();
      scope = 'gym-a';
      catalog.accountChanged();
      delayed.complete(_response('stale_method'));
      await result;
    },
  );
}

Map<String, dynamic> _response(String id) => {
  'trainingMethods': [
    {
      'id': id,
      'version': 1,
      'origin': 'CUSTOM',
      'name': {'es': 'Método propio', 'en': 'Custom method'},
      'description': {'es': 'Pausa.', 'en': 'Rest.'},
      'methodology': {'es': 'Pausa y continúa.', 'en': 'Pause and resume.'},
    },
  ],
};

class _Client implements GraphQlClient {
  _Client(this.respond);

  final Future<Map<String, dynamic>> Function(String) respond;
  int requests = 0;
  Map<String, dynamic> variables = const {};

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) {
    requests++;
    this.variables = variables;
    return respond(document);
  }

  @override
  void close() {}
}
