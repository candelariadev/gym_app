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
