import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:test/test.dart';

void main() {
  test(
    'renueva una sola vez y reintenta con el token nuevo ante 401',
    () async {
      final inner = _FakeClient()..unauthorizedOnce = true;
      var refreshCalls = 0;
      final client = RefreshingGraphQlClient(
        inner: inner,
        trace: const NoopApiTrace(),
        resolveAccessToken: (force, _) async {
          if (force) refreshCalls++;
          return force ? 'new-token' : 'expired-token';
        },
      );

      final result = await client.execute(
        document: 'query Mine { mine }',
        accessToken: 'expired-token',
      );

      expect(result, {'mine': true});
      expect(refreshCalls, 1);
      expect(inner.tokens, ['expired-token', 'new-token']);
    },
  );

  test('no intercepta operaciones publicas sin access token', () async {
    final inner = _FakeClient();
    var resolverCalls = 0;
    final client = RefreshingGraphQlClient(
      inner: inner,
      trace: const NoopApiTrace(),
      resolveAccessToken: (_, _) async {
        resolverCalls++;
        return 'token';
      },
    );

    await client.execute(document: 'mutation Login { login }');

    expect(resolverCalls, 0);
    expect(inner.tokens, [null]);
  });

  test(
    'no reintenta una mutación con las credenciales de otro gimnasio',
    () async {
      final inner = _FakeClient()..unauthorizedOnce = true;
      var scope = 'gym-a';
      final client = RefreshingGraphQlClient(
        inner: inner,
        trace: const NoopApiTrace(),
        sessionScope: () => scope,
        resolveAccessToken: (force, _) async {
          if (!force) return 'token-a';
          scope = 'gym-b';
          return 'token-b';
        },
      );
      await expectLater(
        client.execute(
          document: 'mutation UpdateTrainingMethod { updateTrainingMethod }',
          accessToken: 'token-a',
        ),
        throwsA(isA<ApiClientException>()),
      );
      expect(inner.tokens, ['token-a']);
    },
  );
}

class _FakeClient implements GraphQlClient {
  final tokens = <String?>[];
  bool unauthorizedOnce = false;

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    tokens.add(accessToken);
    if (unauthorizedOnce) {
      unauthorizedOnce = false;
      throw const ApiClientException(
        ApiClientErrorCode.server,
        statusCode: 401,
      );
    }
    return {'mine': true};
  }

  @override
  void close() {}
}
