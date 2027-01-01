import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_app/features/notifications/application/notifications_controller.dart';
import 'package:gymsas_notifications/gymsas_notifications.dart';
import '../../../packages/gymsas_notifications/test/support.dart';

class FakePush implements PushDevice {
  final tokens = StreamController<String>.broadcast(),
      opens = StreamController<PushRoutineReference>.broadcast(),
      messages = StreamController<PushForegroundMessage>.broadcast();
  PushPermission status = PushPermission.allowed;
  Completer<PushPermission>? permissionGate;
  int requests = 0, deletes = 0;
  String value = 'test-device-token';
  final presented = <String>[];
  @override
  bool get supported => true;
  @override
  Stream<String> get tokenChanges => tokens.stream;
  @override
  Stream<PushRoutineReference> get opened => opens.stream;
  @override
  Stream<PushForegroundMessage> get foreground => messages.stream;
  @override
  Future<void> presentForeground(PushForegroundMessage message) async {
    presented.add(message.notificationId);
  }
  @override
  Future<PushPermission> permission() async => status;
  @override
  Future<PushPermission> requestPermission() async {
    requests++;
    return permissionGate == null ? status : permissionGate!.future;
  }

  @override
  Future<String?> token() async => value;
  @override
  Future<void> deleteToken() async {
    deletes++;
  }

  @override
  Future<PushRoutineReference?> initialMessage() async => null;
  Future<void> close() async {
    await tokens.close();
    await opens.close();
    await messages.close();
  }
}

Future<void> waitFor(bool Function() condition) async {
  for (var i = 0; i < 100; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
  expect(condition(), true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('logout limpia el teléfono incluso antes de leer la preferencia push', () async {
    final h = Harness()..online();
    final push = FakePush();
    final c = NotificationsController(repository: h.repo, account: () => h.account, push: push);
    addTearDown(() async { c.dispose(); h.repo.dispose(); await push.close(); });
    await c.beforeLogout();
    expect(h.remote.removals, 1);
    expect(push.deletes, 1);
  });

  test(
    'actualiza cuota después de confirmar el envío, no antes de reservar',
    () async {
      final h = Harness()..online();
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
      );
      addTearDown(() {
        c.dispose();
        h.repo.dispose();
      });
      final entered = Completer<void>(),
          response = Completer<RemoteNotification>();
      h.remote.gate = (n) {
        entered.complete();
        return response.future;
      };
      await c.refreshQuota();
      final operation = c.confirm(target, 'es');
      await entered.future;
      expect(c.busy, contains(target.key));
      expect(c.quotaFresh, false);
      h.remote.quotaRemaining = 0;
      response.complete(h.remote.current);
      await operation;
      expect(c.quota!.remaining, 0);
      expect(c.quotaFresh, true);
      expect(c.busy, isEmpty);
    },
  );
  test(
    'solicita permiso al entrar y registra únicamente tras consentimiento',
    () async {
      final h = Harness()..online(), push = FakePush();
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
        push: push,
      );
      addTearDown(() async {
        c.dispose();
        h.repo.dispose();
        await push.close();
      });
      push.permissionGate = Completer();
      c.start();
      await waitFor(() => push.requests == 1);
      expect(h.remote.registrations, 0);
      push.permissionGate!.complete(PushPermission.allowed);
      await waitFor(() => c.pushRegistered);
      expect(push.requests, 1);
      expect(c.pushRegistered, true);
      expect(h.remote.registrations, 1);
      push.value = 'rotated-token';
      push.tokens.add(push.value);
      await waitFor(() => h.remote.registrations == 2);
      expect(c.pushRegistered, true);
    },
  );
  test(
    'permiso denegado no registra tokens ni oculta el uso offline',
    () async {
      final h = Harness()..online(),
          push = FakePush()..status = PushPermission.denied;
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
        push: push,
      );
      addTearDown(() async {
        c.dispose();
        h.repo.dispose();
        await push.close();
      });
      c.start();
      await waitFor(() => push.requests == 1 && !c.registering);
      expect(c.permission, PushPermission.denied);
      c.accountChanged();
      await c.reloadLocal();
      expect(push.requests, 1);
      expect(c.pushEnabled, false);
      expect(h.remote.registrations, 0);
    },
  );
  test(
    'permiso concedido después en Ajustes registra el dispositivo al volver',
    () async {
      final h = Harness()..online(),
          push = FakePush()..status = PushPermission.denied;
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
        push: push,
      );
      addTearDown(() async {
        c.dispose();
        h.repo.dispose();
        await push.close();
      });
      c.start();
      await waitFor(() => push.requests == 1 && !c.registering);
      c.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await c.refresh();
      expect(h.remote.registrations, 0);
      push.status = PushPermission.allowed;
      c.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await waitFor(() => c.pushRegistered);
      expect(c.pushEnabled, true);
      expect(await h.repo.pushEnabled(), true);
      expect(h.remote.registrations, 1);
      expect(push.requests, 1);
    },
  );
  test(
    'volver a la app no reactiva los avisos desactivados por el usuario',
    () async {
      final h = Harness()..online(),
          push = FakePush()..status = PushPermission.denied;
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
        push: push,
      );
      addTearDown(() async {
        c.dispose();
        h.repo.dispose();
        await push.close();
      });
      await c.enablePush();
      push.status = PushPermission.allowed;
      await c.refresh();
      expect(c.pushRegistered, true);
      await c.disablePush();
      c.didChangeAppLifecycleState(AppLifecycleState.resumed);
      await c.refresh();
      expect(c.pushEnabled, false);
      expect(await h.repo.pushEnabled(), false);
      expect(h.remote.registrations, 1);
    },
  );
  test(
    'permiso que termina después de cambiar cuenta no registra en otra identidad',
    () async {
      final h = Harness()..online(),
          push = FakePush()..permissionGate = Completer();
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
        push: push,
      );
      addTearDown(() async {
        c.dispose();
        h.repo.dispose();
        await push.close();
      });
      final operation = c.enablePush();
      h.account = session(scope: 'backend/other/user');
      h.repo.accountChanged();
      c.accountChanged();
      push.permissionGate!.complete(PushPermission.allowed);
      await operation;
      await c.reloadLocal();
      expect(h.remote.registrations, 0);
      expect(c.pushEnabled, false);
    },
  );
  test(
    'antes de logout desregistra, borra token y conserva preferencias y cola protegida',
    () async {
      final h = Harness()..online(), push = FakePush();
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
        push: push,
      );
      addTearDown(() async {
        c.dispose();
        h.repo.dispose();
        await push.close();
      });
      await c.enablePush();
      await h.repo.rememberConfirmed(target);
      await c.beforeLogout();
      expect(h.remote.removals, 1);
      expect(push.deletes, 1);
      expect(c.pushRegistered, false);
      expect(await h.repo.pushEnabled(), true);
      expect(await h.repo.deviceRemovalPending(), false);
      expect((await h.repo.history()).length, 1);
    },
  );
  test(
    'desactivar sin conexión conserva una baja durable y no afirma desactivación remota',
    () async {
      final h = Harness()..online(), push = FakePush();
      final c = NotificationsController(
        repository: h.repo,
        account: () => h.account,
        push: push,
      );
      addTearDown(() async {
        c.dispose();
        h.repo.dispose();
        await push.close();
      });
      await c.enablePush();
      h.account = session(online: false);
      await c.disablePush();
      expect(await h.repo.pushEnabled(), false);
      expect(await h.repo.deviceRemovalPending(), true);
      expect(c.deviceRemovalPending, true);
      h.online();
      await h.repo.flushDeviceRemoval();
      expect(await h.repo.deviceRemovalPending(), false);
      expect(h.remote.removals, 1);
    },
  );
  test('un aviso solo se publica para la cuenta que activó el dispositivo', () async {
    final h = Harness()..online(), push = FakePush();
    final c = NotificationsController(
      repository: h.repo,
      account: () => h.account,
      push: push,
    );
    addTearDown(() async {
      c.dispose();
      h.repo.dispose();
      await push.close();
    });
    c.start();
    await c.enablePush();
    push.messages.add(
      const PushForegroundMessage(
        notificationId: 'n',
        type: 'routine_ready',
      ),
    );
    await waitFor(() => push.presented.length == 1);
    h.account = session(scope: 'new/tenant/user');
    h.repo.accountChanged();
    c.accountChanged();
    expect(c.entries, isEmpty);
    expect(c.quota, isNull);
    push.messages.add(
      const PushForegroundMessage(
        notificationId: 'n-after-switch',
        type: 'tenant_announcement',
      ),
    );
    await Future<void>.delayed(Duration.zero);
    expect(push.presented, ['n']);
  });

  test('publica dos avisos distintos en la bandeja del sistema', () async {
    final h = Harness()..online(), push = FakePush();
    final c = NotificationsController(
      repository: h.repo,
      account: () => h.account,
      push: push,
    );
    addTearDown(() async {
      c.dispose();
      h.repo.dispose();
      await push.close();
    });
    c.start();
    await c.enablePush();
    for (final id in ['primero', 'segundo']) {
      push.messages.add(
        PushForegroundMessage(notificationId: id, type: 'tenant_announcement'),
      );
    }
    await waitFor(() => push.presented.length == 2);
    expect(push.presented, ['primero', 'segundo']);
  });
}
