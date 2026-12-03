import 'package:flutter/foundation.dart';
import 'package:gymsas_membership/gymsas_membership.dart';

class GymMembershipController extends ChangeNotifier {
  GymMembershipController(this._getMembership);

  final GetMyGymMembershipUseCase _getMembership;
  GymMembership? _membership;
  bool _loading = false;
  bool _failed = false;
  bool _disposed = false;

  GymMembership? get membership => _membership;
  bool get loading => _loading;
  bool get failed => _failed;

  Future<void> load() async {
    if (_loading) return;
    _loading = true;
    _failed = false;
    _notify();
    try {
      _membership = await _getMembership();
    } on Object {
      _failed = true;
    } finally {
      _loading = false;
      _notify();
    }
  }

  void accountChanged() {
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
