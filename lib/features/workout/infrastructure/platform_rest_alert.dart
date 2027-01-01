import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:gymsas_offline/gymsas_offline.dart';

import '../application/rest_alert.dart';

/// Usa el canal nativo de Android e iOS. En otras plataformas no hace nada.
class PlatformRestAlert implements RestAlert {
  PlatformRestAlert({OfflineDocumentStore? preferences})
    : _preferences = preferences;

  static const _channel = MethodChannel('gymsas/rest_alert');
  static const _preferenceKey = 'device-rest-alert';

  /// Pasado este margen el aviso del sistema ya sonó con la app en segundo
  /// plano, y repetirlo al volver sería confuso.
  static const _maxDelay = Duration(seconds: 2);

  final OfflineDocumentStore? _preferences;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  Future<T?> _invoke<T>(String method, [Object? arguments]) async {
    if (!_supported) return null;
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on PlatformException {
      // El aviso es una ayuda: su fallo no interrumpe el entrenamiento.
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  /// En segundo plano actúa el aviso del sistema, no la app.
  bool get _visible => switch (WidgetsBinding.instance.lifecycleState) {
    null || AppLifecycleState.resumed || AppLifecycleState.inactive => true,
    _ => false,
  };

  @override
  Future<RestAlertDelivery> schedule(
    DateTime endsAt,
    RestAlertCopy copy,
  ) async {
    final delivery = await _invoke<String>('schedule', {
      'endsAt': endsAt.millisecondsSinceEpoch,
      'title': copy.title,
      'body': copy.body,
    });
    return switch (delivery) {
      'delayed' => RestAlertDelivery.delayed,
      'blocked' => RestAlertDelivery.blocked,
      _ => RestAlertDelivery.exact,
    };
  }

  @override
  Future<void> cancel() => _invoke<void>('cancel');

  @override
  Future<void> countdown() async {
    if (_visible) await _invoke<void>('tick');
  }

  @override
  Future<void> restFinished(Duration late) async {
    if (!_visible) return;
    await _invoke<void>('cancel');
    if (late < _maxDelay) await _invoke<void>('play');
  }

  @override
  Future<void> openSettings(RestAlertDelivery delivery) =>
      _invoke<void>('openSettings', delivery.name);

  @override
  Future<bool> isEnabled() async {
    try {
      return (await _preferences?.read(_preferenceKey))?['enabled'] != false;
    } on Object {
      return true;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    try {
      await _preferences?.update<void>(_preferenceKey, (document) {
        document['enabled'] = enabled;
      });
    } on Object {
      // La elección sigue vigente durante esta sesión.
    }
  }
}
