import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymsas_firebase_messaging/gymsas_firebase_messaging.dart';
import 'package:gymsas_notifications/gymsas_notifications.dart'
    hide RemoteNotification;

class _LogoutMessaging extends Fake implements FirebaseMessaging {
  final calls = <String>[];
  @override
  Future<void> setForegroundNotificationPresentationOptions({bool alert = false, bool badge = false, bool sound = false}) async {
    calls.add('foreground:$alert/$badge/$sound');
  }
  @override
  Future<void> setAutoInitEnabled(bool enabled) async => calls.add('auto:$enabled');
  @override
  Future<void> deleteToken() async => calls.add('delete');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('iOS limpia el centro de notificaciones aunque Firebase falle', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('gymsas/push_notifications');
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async { calls.add(call.method); });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final push = FirebasePushDevice(initialize: () async { throw StateError('offline'); });
    await expectLater(push.deleteToken(), throwsStateError);
    expect(calls, ['clear']);
    final sdk = _LogoutMessaging();
    await FirebasePushDevice(messaging: sdk).deleteToken();
    expect(calls, ['clear','clear']);
    expect(sdk.calls, ['foreground:false/false/false', 'auto:false', 'delete']);
  });


  test(
    'convierte sólo referencias mínimas y seguras, sin filtrar el SDK al dominio',
    () {
      final r = FirebasePushDevice.reference(
        const RemoteMessage(
          data: {
            'type': 'routine_ready',
            'routine_id': 'routine-123',
            'notification_id': 'n-123',
            'private': 'ignored',
          },
        ),
      );
      expect(r, isA<PushRoutineReference>());
      expect(r!.routineId, 'routine-123');
    },
  );
  test('rechaza navegación arbitraria y mensajes ajenos a rutinas', () {
    for (final data in <Map<String, dynamic>>[
      {'type': 'other', 'routine_id': 'r', 'notification_id': 'n'},
      {
        'type': 'routine_ready',
        'routine_id': 'https://unsafe.test',
        'notification_id': 'n',
      },
      {'type': 'routine_ready', 'routine_id': 'r'},
      {'type': 'routine_ready', 'routine_id': 42, 'notification_id': 'n'},
    ]) {
      expect(FirebasePushDevice.reference(RemoteMessage(data: data)), isNull);
    }
  });
  test('conserva anuncios del tenant para mostrarlos en primer plano', () {
    final message = FirebasePushDevice.foregroundMessage(
      const RemoteMessage(
        data: {
          'type': 'tenant_announcement',
          'notification_id': 'announcement-123',
        },
        notification: RemoteNotification(
          title: 'Aviso del gimnasio',
          body: 'Hoy cerramos a las 20:00.',
        ),
      ),
    );
    expect(message, isNotNull);
    expect(message!.type, 'tenant_announcement');
    expect(message.title, 'Aviso del gimnasio');
    expect(message.body, 'Hoy cerramos a las 20:00.');
    expect(message.platformMessageId, isNull);
  });
  test('Android publica cada aviso en la bandeja con su ID', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    const channel = MethodChannel('gymsas/push_notifications');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return true;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final device = FirebasePushDevice();
    await device.presentForeground(
      const PushForegroundMessage(
        notificationId: 'first',
        type: 'tenant_announcement',
        title: 'Aviso',
        body: 'Mensaje',
      ),
    );
    final routineMessage = FirebasePushDevice.foregroundMessage(
      const RemoteMessage(
        messageId: 'fcm-routine',
        data: {
          'type': 'routine_ready',
          'routine_id': 'routine-1',
          'notification_id': 'second',
        },
      ),
    );
    await device.presentForeground(routineMessage!);
    expect(calls.map((call) => call.method), ['show', 'show']);
    expect(calls.map((call) => call.arguments['id']), ['first', 'second']);
    expect(calls.map((call) => call.arguments['messageId']), [null, 'fcm-routine']);
  });
  test('plataformas no soportadas no inicializan Firebase Messaging', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final device = FirebasePushDevice();
    expect(device.supported, false);
    expect(await device.permission(), PushPermission.unsupported);
    expect(await device.requestPermission(), PushPermission.unsupported);
    expect(await device.token(), isNull);
    expect(await device.initialMessage(), isNull);
  });
}
