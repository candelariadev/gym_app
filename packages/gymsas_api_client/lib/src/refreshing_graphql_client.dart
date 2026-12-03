import 'api_client_exception.dart';
import 'api_trace.dart';
import 'graphql_client.dart';
import 'graphql_exception.dart';

typedef AccessTokenResolver =
    Future<String?> Function(bool forceRefresh, String? rejectedToken);

/// Authenticated GraphQL interceptor with one refresh and one retry maximum.
class RefreshingGraphQlClient implements GraphQlClient {
  RefreshingGraphQlClient({
    required GraphQlClient inner,
    required AccessTokenResolver resolveAccessToken,
    Object? Function()? sessionScope,
    this.trace = const DeveloperApiTrace(),
  }) : _inner = inner,
       _resolveAccessToken = resolveAccessToken,
       _sessionScope = sessionScope;

  final GraphQlClient _inner;
  final AccessTokenResolver _resolveAccessToken;
  final Object? Function()? _sessionScope;
  final ApiTrace trace;
  bool _isClosed = false;

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    if (accessToken == null) {
      return _inner.execute(document: document, variables: variables);
    }

    final scope = _sessionScope?.call();
    void requireSameSession() {
      if (_sessionScope?.call() != scope) {
        throw const ApiClientException(
          ApiClientErrorCode.server,
          statusCode: 401,
        );
      }
    }

    final currentToken = await _resolveAccessToken(false, null);
    requireSameSession();
    if (currentToken == null || currentToken.isEmpty) {
      throw const ApiClientException(
        ApiClientErrorCode.server,
        statusCode: 401,
      );
    }

    try {
      final response = await _inner.execute(
        document: document,
        variables: variables,
        accessToken: currentToken,
      );
      requireSameSession();
      return response;
    } on Object catch (error) {
      if (!_isUnauthorized(error)) rethrow;
      requireSameSession();
      trace.record('graphql_access_token_refresh_started', const {});
      final refreshedToken = await _resolveAccessToken(true, currentToken);
      requireSameSession();
      if (refreshedToken == null || refreshedToken.isEmpty) rethrow;
      trace.record('graphql_access_token_refresh_completed', const {});
      final response = await _inner.execute(
        document: document,
        variables: variables,
        accessToken: refreshedToken,
      );
      requireSameSession();
      return response;
    }
  }

  bool _isUnauthorized(Object error) {
    if (error case ApiClientException(:final statusCode)) {
      return statusCode == 401;
    }
    if (error case GraphQlException(:final errors)) {
      return errors.any((item) => item.extensions['httpStatus'] == 401);
    }
    return false;
  }

  @override
  void close() {
    if (_isClosed) return;
    _isClosed = true;
    _inner.close();
  }
}
