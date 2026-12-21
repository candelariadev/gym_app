import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gymsas_notifications/gymsas_notifications.dart';

class FirebasePushDevice implements PushDevice {
  FirebasePushDevice({
    FirebaseMessaging? messaging,
    Future<void> Function()? initialize,
  }) : _provided = messaging,
       _initialize = initialize;

  final FirebaseMessaging? _provided;
  final Future<void> Function()? _initialize;
  static const _notificationsChannel = MethodChannel(
    'gymsas/push_notifications',
  );

  Future<FirebaseMessaging> _messaging() async {
    await _initialize?.call();
    return _provided ?? FirebaseMessaging.instance;
  }

  @override
  bool get supported =>
      !kIsWeb &&
      {
        TargetPlatform.android,
        TargetPlatform.iOS,
      }.contains(defaultTargetPlatform);
  @override
  Stream<String> get tokenChanges async* {
    if (supported) yield* (await _messaging()).onTokenRefresh;
  }

  @override
  Stream<PushRoutineReference> get opened => supported
      ? FirebaseMessaging.onMessageOpenedApp
            .map(reference)
            .where((r) => r != null)
            .cast<PushRoutineReference>()
      : const Stream.empty();
  @override
  Stream<PushForegroundMessage> get foreground => supported
      ? FirebaseMessaging.onMessage
            .map((remote) {
              final message = foregroundMessage(remote);
              if (kDebugMode && message == null) {
                debugPrint('[gymsas.push] foreground_unsupported_payload');
              }
              return message;
            })
            .where((r) => r != null)
            .cast<PushForegroundMessage>()
      : const Stream.empty();
  static PushRoutineReference? reference(RemoteMessage message) {
    final d = message.data;
    final routine = d['routine_id'], id = d['notification_id'];
    final safe = RegExp(r'^[a-zA-Z0-9_-]{1,128}$');
    if (d['type'] != 'routine_ready' ||
        routine is! String ||
        id is! String ||
        !safe.hasMatch(routine) ||
        !safe.hasMatch(id)) {
      return null;
    }
    return PushRoutineReference(routineId: routine, notificationId: id);
  }

  @override
  Future<void> presentForeground(PushForegroundMessage message) async {
    if (!supported || defaultTargetPlatform != TargetPlatform.android) return;
    final posted = await _notificationsChannel.invokeMethod<bool>('show', {
      'id': message.notificationId,
      'title': message.title,
      'body': message.body,
      'messageId': ?message.platformMessageId,
    });
    if (kDebugMode) {
      debugPrint(
        '[gymsas.push] system_notification id=${message.notificationId} posted=$posted',
      );
    }
  }

  static PushForegroundMessage? foregroundMessage(RemoteMessage message) {
    final data = message.data;
    final type = data['type'], id = data['notification_id'];
    final safe = RegExp(r'^[a-zA-Z0-9_-]{1,128}$');
    if (type is! String ||
        id is! String ||
        !{'routine_ready', 'tenant_announcement'}.contains(type) ||
        !safe.hasMatch(id)) {
      return null;
    }
    final routineReference = type == 'routine_ready'
        ? reference(message)
        : null;
    if (type == 'routine_ready' && routineReference == null) return null;
    String? safeCopy(String? value, int maxLength) {
      final copy = value?.trim();
      if (copy == null || copy.isEmpty || copy.length > maxLength) return null;
      return copy;
    }

    return PushForegroundMessage(
      notificationId: id,
      type: type,
      title: safeCopy(message.notification?.title, 80),
      body: safeCopy(message.notification?.body, 500),
      platformMessageId: routineReference == null ? null : message.messageId,
    );
  }

  PushPermission _permission(AuthorizationStatus value) => switch (value) {
    AuthorizationStatus.authorized ||
    AuthorizationStatus.provisional => PushPermission.allowed,
    AuthorizationStatus.denied => PushPermission.denied,
    _ => PushPermission.notDetermined,
  };
  @override
  Future<PushPermission> permission() async {
    if (!supported) return PushPermission.unsupported;
    final messaging = await _messaging();
    return _permission(
      (await messaging.getNotificationSettings()).authorizationStatus,
    );
  }

  @override
  Future<PushPermission> requestPermission() async {
    if (!supported) return PushPermission.unsupported;
    final messaging = await _messaging();
    final value = _permission(
      (await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      )).authorizationStatus,
    );
    if (value == PushPermission.allowed) {
      await messaging.setAutoInitEnabled(true);
    }
    return value;
  }

  @override
  Future<String?> token() async {
    if (!supported || await permission() != PushPermission.allowed) return null;
    // La app sólo solicita token con opt-in durable de la cuenta activa.
    // Logout deshabilita auto-init; una sesión posterior debe restaurarlo.
    final messaging = await _messaging();
    await messaging.setAutoInitEnabled(true);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      if (await messaging.getAPNSToken() == null) return null;
      await messaging.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
    return messaging.getToken();
  }

  @override
  Future<void> deleteToken() async {
    if (!supported) return;
    try {
      await _notificationsChannel.invokeMethod<void>('clear');
    } finally {
      final messaging = await _messaging();
      try {
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          await messaging.setForegroundNotificationPresentationOptions(
            alert: false, badge: false, sound: false,
          );
        }
      } finally {
        try {
          await messaging.setAutoInitEnabled(false);
        } finally {
          await messaging.deleteToken();
        }
      }
    }
  }

  @override
  Future<PushRoutineReference?> initialMessage() async {
    if (!supported) return null;
    final message = await (await _messaging()).getInitialMessage();
    return message == null ? null : reference(message);
  }
}
