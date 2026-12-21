import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';

abstract interface class InternetReachability {
  Future<bool> get hasInternetAccess;
  Stream<bool> get onStatusChange;
  Future<void> close();
}

class CheckedInternetReachability implements InternetReachability {
  CheckedInternetReachability._(this._connection);

  factory CheckedInternetReachability.production() =>
      CheckedInternetReachability._(
        InternetConnection.createInstance(
          checkInterval: const Duration(seconds: 8),
        ),
      );

  final InternetConnection _connection;

  @override
  Future<bool> get hasInternetAccess => _connection.hasInternetAccess;

  @override
  Stream<bool> get onStatusChange => _connection.onStatusChange.map(
    (status) => status == InternetStatus.connected,
  );

  @override
  Future<void> close() => _connection.dispose();
}

class InternetAvailabilityController extends ChangeNotifier
    implements ValueListenable<bool?> {
  InternetAvailabilityController({required InternetReachability reachability})
    : _reachability = reachability;

  factory InternetAvailabilityController.production() =>
      InternetAvailabilityController(
        reachability: CheckedInternetReachability.production(),
      );

  final InternetReachability _reachability;
  StreamSubscription<bool>? _subscription;
  AppLifecycleListener? _lifecycle;
  bool? _online;
  bool _active = false;
  bool _started = false;
  bool _disposed = false;

  @override
  bool? get value => _online;

  void start() {
    if (_started || _disposed) return;
    _started = true;
    _lifecycle = AppLifecycleListener(
      onResume: _resume,
      onPause: _pause,
      onHide: _pause,
      onDetach: _pause,
    );
    _resume();
  }

  Future<void> refresh() async {
    if (!_active || _disposed) return;
    try {
      final online = await _reachability.hasInternetAccess;
      if (_active && !_disposed) _setOnline(online);
    } on Object {
      if (_active && !_disposed) _setOnline(false);
    }
  }

  void _resume() {
    if (_disposed || _active) return;
    _active = true;
    _subscription = _reachability.onStatusChange.listen(
      _setOnline,
      onError: (_) => _setOnline(false),
    );
    unawaited(refresh());
  }

  void _pause() {
    if (!_active) return;
    _active = false;
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) unawaited(subscription.cancel());
    _setOnline(null);
  }

  void _setOnline(bool? online) {
    if (_disposed || _online == online) return;
    _online = online;
    notifyListeners();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _active = false;
    _lifecycle?.dispose();
    final subscription = _subscription;
    _subscription = null;
    if (subscription != null) unawaited(subscription.cancel());
    unawaited(_reachability.close());
    super.dispose();
  }
}

class InternetAvailabilityScope
    extends InheritedNotifier<ValueListenable<bool?>> {
  const InternetAvailabilityScope({
    super.key,
    required ValueListenable<bool?> availability,
    required super.child,
  }) : super(notifier: availability);

  static bool isOnline(BuildContext context) => statusOf(context) == true;

  static bool? statusOf(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<InternetAvailabilityScope>()
          ?.notifier
          ?.value;
}
