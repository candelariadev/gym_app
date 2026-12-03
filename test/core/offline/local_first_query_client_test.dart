import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_offline/gymsas_offline.dart';

void main() {
  test(
    'catalogo consultado sobrevive reapertura y no depende de la red',
    () async {
      final storage = _Storage();
      var online = true;
      final remote = _Client()..response = {'exercises': 'cached'};
      LocalFirstQueryClient create() => LocalFirstQueryClient(
        remote: remote,
        store: SerializedOfflineDocumentStore(storage),
        scope: () => 'tenant/user',
        canRequest: () => online,
        cacheable: (_) => true,
      );
      final first = create();
      expect(await first.execute(document: 'query Exercises { exercises }'), {
        'exercises': 'cached',
      });
      online = false;
      final reopened = create();
      expect(
        await reopened.execute(document: 'query Exercises { exercises }'),
        {'exercises': 'cached'},
      );
      expect(remote.calls, 1);
    },
  );

  test(
    'catalogo conectado devuelve la respuesta remota aunque exista cache',
    () async {
      final storage = _Storage();
      final remote = _Client();
      final store = SerializedOfflineDocumentStore(storage);
      final first = LocalFirstQueryClient(
        remote: remote,
        store: store,
        scope: () => 'tenant/user',
        canRequest: () => true,
        cacheable: (_) => true,
      );
      expect(await first.execute(document: 'query Exercises { exercises }'), {
        'exercises': 'remote-1',
      });

      remote.response = {'exercises': 'remote-2'};
      final reopened = LocalFirstQueryClient(
        remote: remote,
        store: store,
        scope: () => 'tenant/user',
        canRequest: () => true,
        cacheable: (_) => true,
      );

      expect(
        await reopened.execute(document: 'query Exercises { exercises }'),
        {'exercises': 'remote-2'},
      );
      expect(remote.calls, 2);
    },
  );

  test('catalogo usa cache cuando falla la consulta remota', () async {
    final storage = _Storage();
    final remote = _Client();
    final store = SerializedOfflineDocumentStore(storage);
    final first = LocalFirstQueryClient(
      remote: remote,
      store: store,
      scope: () => 'tenant/user',
      canRequest: () => true,
      cacheable: (_) => true,
    );
    await first.execute(document: 'query Exercises { exercises }');
    remote.failure = const ApiClientException(ApiClientErrorCode.network);

    final reopened = LocalFirstQueryClient(
      remote: remote,
      store: store,
      scope: () => 'tenant/user',
      canRequest: () => true,
      cacheable: (_) => true,
    );

    expect(await reopened.execute(document: 'query Exercises { exercises }'), {
      'exercises': 'remote-1',
    });
  });

  test(
    'mutaciones nunca se guardan como consultas aunque el callback las acepte',
    () async {
      final storage = _Storage();
      final remote = _Client();
      final client = LocalFirstQueryClient(
        remote: remote,
        store: SerializedOfflineDocumentStore(storage),
        scope: () => 'user',
        canRequest: () => true,
        cacheable: (_) => true,
      );
      await client.execute(document: 'mutation DoNotCache { update }');
      await client.execute(document: 'mutation DoNotCache { update }');
      expect(remote.calls, 2);
      expect(storage.values, isEmpty);
    },
  );

  test(
    'respuesta de catalogo de cuenta anterior no se persiste en la nueva',
    () async {
      final storage = _Storage();
      final remote = _Client();
      var scope = 'account-A';
      final store = SerializedOfflineDocumentStore(storage);
      final client = LocalFirstQueryClient(
        remote: remote,
        store: store,
        scope: () => scope,
        canRequest: () => true,
        cacheable: (_) => true,
      );
      await client.execute(document: 'query Exercises { exercises }');
      remote.gate = Completer<Map<String, dynamic>>();
      final pending = client.execute(document: 'query Exercises { exercises }');
      final rejected = expectLater(pending, throwsA(isA<ApiClientException>()));
      await Future<void>.delayed(Duration.zero);
      scope = 'account-B';
      remote.gate!.complete({'exercises': 'private-A'});
      await rejected;
      expect((await store.read(scope))['queries'], isNull);
      expect((await store.read('account-A'))['queries'], isNotNull);
    },
  );
}

class _Storage implements OfflineValueStorage {
  final values = <String, String>{};
  @override
  Future<String?> read(String key) async => values[key];
  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }
}

class _Client implements GraphQlClient {
  int calls = 0;
  Completer<Map<String, dynamic>>? gate;
  Map<String, dynamic> response = {'exercises': 'remote-1'};
  Object? failure;
  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    calls++;
    if (failure case final error?) throw error;
    return gate?.future ?? response;
  }

  @override
  void close() {}
}
