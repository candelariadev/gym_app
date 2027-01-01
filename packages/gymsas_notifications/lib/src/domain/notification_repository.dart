import 'notification_models.dart';

abstract interface class NotificationsRepository {
  Stream<void> get changes;
  Future<List<RoutineNotification>> history();
  Future<List<ReceivedNotification>> cachedInbox();
  Future<List<ReceivedNotification>> refreshInbox();
  Future<List<ReceivedNotification>> markInboxRead(Set<String> ids);
  Future<void> rememberConfirmed(ConfirmedRoutineTarget target);
  Future<void> confirm(String targetKey, String language);
  Future<void> retry(String targetKey, {bool acknowledgeDuplicateRisk = false});
  Future<NotificationQuota?> cachedQuota();
  Future<NotificationQuota> refreshQuota();
  Future<void> synchronize();
  /// [deniedBySystem] distinguishes a rejected system permission from an
  /// explicit opt-out inside the app.
  Future<void> setPushEnabled(bool value, {bool deniedBySystem = false});
  Future<bool> pushDeniedBySystem();
  /// Null until this account has made a choice on this installation.
  Future<bool?> pushEnabled();
  Future<void> deferDeviceRemoval();
  Future<bool> deviceRemovalPending();
  Future<void> flushDeviceRemoval();
  Future<String> installationId();
  Future<void> registerDevice(
    String id,
    String token, {
    required String expectedScope,
  });
  Future<void> unregisterDevice(String id, {required String expectedScope});
}

abstract interface class NotificationRemote {
  Future<List<ReceivedNotification>> inbox(String accessToken);
  Future<RemoteNotification> notify(
    ConfirmedRoutineTarget target,
    String language,
    String idempotencyKey,
    String accessToken,
  );
  Future<RemoteNotification> status(String id, String accessToken);
  Future<RemoteNotification> retry(
    String id,
    bool acknowledgeRisk,
    String accessToken,
  );
  Future<NotificationQuota> quota(String accessToken);
  Future<void> registerDevice(String id, String token, String accessToken);
  Future<void> unregisterDevice(String id, String accessToken);
}
