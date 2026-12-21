import 'package:flutter/foundation.dart';
import 'package:gymsas_membership/gymsas_membership.dart';

class GymMembershipController extends ChangeNotifier {
  GymMembershipController(this._getMembership);

  final GetMyGymMembershipUseCase _getMembership;
  GymMembership? _membership;
  bool _loading = false;
  bool _failed = false;
  bool _disposed = false;
  int _accountVersion = 0;

  GymMembership? get membership => _membership;
  bool get loading => _loading;
  bool get failed => _failed;

  Future<void> load() async {
    if (_loading) return;
    final version = _accountVersion;
    _loading = true;
    _failed = false;
    _notify();
    try {
      final result = await _getMembership();
      if (version == _accountVersion) _membership = result;
    } on Object {
      if (version == _accountVersion) _failed = true;
    } finally {
      if (version == _accountVersion) {
        _loading = false;
        _notify();
      }
    }
  }

  void accountChanged() {
    _accountVersion++;
    _membership = null;
    _failed = false;
    _loading = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
