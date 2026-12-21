import 'package:gymsas_api_client/gymsas_api_client.dart';
import 'package:gymsas_offline/gymsas_offline.dart';
import '../domain/notification_models.dart';
import '../domain/notification_repository.dart';
import '../infrastructure/durable_notifications_repository.dart';
import '../infrastructure/graphql_notification_remote.dart';

class NotificationsModule {
  NotificationsModule._(
    this.repository,
    this._client,
    this._removalClient,
    this._durable,
  );
  factory NotificationsModule.production({
    required String graphQlEndpoint,
    required OfflineDocumentStore store,
    required NotificationAccount? Function() account,
    ApiTrace trace = const DeveloperApiTrace(),
    GraphQlClient? graphQlClient,
  }) {
    final client =
        graphQlClient ??
        HttpGraphQlClient(
          endpoint: graphQlEndpoint,
          trace: trace,
          timeout: const Duration(seconds: 12),
        );
    // Logout freezes automatic token refresh. Removal uses the outgoing
    // account's explicit credential and must never adopt a newer session.
    final removalClient = HttpGraphQlClient(
      endpoint: graphQlEndpoint,
      trace: trace,
      timeout: const Duration(seconds: 3),
    );
    final repository = DurableNotificationsRepository(
      store: store,
      remote: GraphQlNotificationRemote(client, removalClient: removalClient),
      account: account,
    );
    return NotificationsModule._(repository, client, removalClient, repository);
  }
  final NotificationsRepository repository;
  final GraphQlClient _client;
  final GraphQlClient _removalClient;
  final DurableNotificationsRepository _durable;
  void accountChanged() => _durable.accountChanged();
  void dispose() {
    _durable.dispose();
    _client.close();
    _removalClient.close();
  }
}
