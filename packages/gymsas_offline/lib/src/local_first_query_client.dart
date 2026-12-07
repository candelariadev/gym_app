import 'dart:convert';
import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'offline_document_store.dart';

/// An explicitly opted-in, bounded query cache. Never caches auth or mutations.
class LocalFirstQueryClient implements GraphQlClient {
  LocalFirstQueryClient({
    required this.remote,
    required this.store,
    required this.scope,
    required this.canRequest,
    required this.cacheable,
    this.freshFor = Duration.zero,
    this.invalidatesCache,
    this.sessionGeneration,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;
  final GraphQlClient remote;
  final OfflineDocumentStore store;
  final String? Function() scope;
  final bool Function() canRequest;
  final bool Function(String document) cacheable;
  final Duration freshFor;
  final bool Function(String document)? invalidatesCache;
  final Object? Function()? sessionGeneration;
  final DateTime Function() _clock;
  final _recent =
      <(String, String, Object?), (DateTime, Map<String, dynamic>)>{};
  final _inFlight =
      <(String, String, Object?, int), Future<Map<String, dynamic>>>{};
  int _revision = 0;
  bool _closed = false;

  @override
  Future<Map<String, dynamic>> execute({
    required String document,
    Map<String, dynamic> variables = const {},
    String? accessToken,
  }) async {
    final account = scope();
    if (account == null || _closed) {
      throw const ApiClientException(ApiClientErrorCode.network);
    }
    final session = sessionGeneration?.call();
    bool hasSameAccount() =>
        !_closed && scope() == account && sessionGeneration?.call() == session;
    if (!cacheable(document) || !RegExp(r'^\s*query\b').hasMatch(document)) {
      final result = await remote.execute(
        document: document,
        variables: variables,
        accessToken: accessToken,
      );
      if (!hasSameAccount()) {
        throw const ApiClientException(ApiClientErrorCode.network);
      }
      if (invalidatesCache?.call(document) == true) {
        _revision++;
        _recent.clear();
      }
      return result;
    }
    final key = jsonEncode([document, variables]);
    final cacheKey = (account, key, session);
    final cachedInMemory = _recent[cacheKey];
    if (cachedInMemory != null) {
      final age = _clock().difference(cachedInMemory.$1);
      if (!age.isNegative && age < freshFor) return cachedInMemory.$2;
    }
    final revision = _revision;
    bool isCurrent() => hasSameAccount() && revision == _revision;
    void requireCurrent() {
      if (!isCurrent()) {
        throw const ApiClientException(ApiClientErrorCode.network);
      }
    }

    Future<Map<String, dynamic>> load() async {
      final snapshot = await store.read(account);
      requireCurrent();
      final cached = (snapshot['queries'] as Map?)?[key];
      if (!canRequest()) {
        if (cached is Map) return Map<String, dynamic>.from(cached);
        throw const ApiClientException(ApiClientErrorCode.network);
      }
      try {
        final result = await remote.execute(
          document: document,
          variables: variables,
          accessToken: accessToken,
        );
        requireCurrent();
        await store.update(account, (document) {
          requireCurrent();
          final queries = Map<String, dynamic>.from(
            document['queries'] as Map? ?? {},
          );
          queries.remove(key);
          queries[key] = result;
          while (queries.length > 128) {
            queries.remove(queries.keys.first);
          }
          document['queries'] = queries;
        });
        requireCurrent();
        if (freshFor > Duration.zero) {
          _recent.remove(cacheKey);
          _recent[cacheKey] = (_clock(), result);
          while (_recent.length > 128) {
            _recent.remove(_recent.keys.first);
          }
        }
        return result;
      } on Object catch (error) {
        if (cached is Map && isCurrent() && _isTransient(error)) {
          return Map<String, dynamic>.from(cached);
        }
        rethrow;
      }
    }

    final requestKey = (account, key, session, revision);
    final pending = _inFlight[requestKey];
    if (pending != null) return pending;
    final request = load();
    _inFlight[requestKey] = request;
    try {
      return await request;
    } finally {
      _inFlight.remove(requestKey);
    }
  }

  bool _isTransient(Object error) {
    bool retryableStatus(Object? status) {
      final code = int.tryParse(status.toString());
      return code != null && (code == 429 || code >= 500 && code <= 599);
    }

    return switch (error) {
      ApiClientException(:final code, :final statusCode) =>
        statusCode == null
            ? code == ApiClientErrorCode.network ||
                  code == ApiClientErrorCode.timeout
            : retryableStatus(statusCode),
      GraphQlException(:final errors) =>
        errors.isNotEmpty &&
            errors.every(
              (item) => retryableStatus(item.extensions['httpStatus']),
            ),
      _ => false,
    };
  }

  @override
  void close() {
    _closed = true;
    _recent.clear();
    remote.close();
  }
}
