import 'package:flutter/foundation.dart';

import '../models/user_profile.dart';
import '../services/notification_service.dart';
import '../services/supabase_service.dart';

enum AuthStatus { unknown, signedOut, needsPhone, ready }

/// Holds the signed-in user + profile and exposes auth actions.
/// Role-based routing keys off [profile.role]; [status] drives the gate.
class AuthProvider extends ChangeNotifier {
  final _svc = SupabaseService.instance;

  AuthStatus _status = AuthStatus.unknown;
  UserProfile? _profile;

  AuthStatus get status => _status;
  UserProfile? get profile => _profile;

  AuthProvider() {
    _svc.authChanges.listen((_) => refresh());
    refresh();
  }

  Future<void> refresh() async {
    try {
      if (_svc.currentUser == null) {
        _set(AuthStatus.signedOut, null);
        return;
      }
      // Don't let a slow/failed profile fetch hang the app on the splash.
      final p = await _svc.myProfile().timeout(const Duration(seconds: 10));
      if (p == null) {
        _set(AuthStatus.signedOut, null);
      } else if (p.needsPhone) {
        _set(AuthStatus.needsPhone, p);
      } else {
        _set(AuthStatus.ready, p);
        NotificationService.instance.init(); // register FCM token (fire-and-forget)
      }
    } catch (e) {
      debugPrint('auth refresh failed: $e');
      _set(AuthStatus.signedOut, null); // fall back to sign-in rather than hang
    }
  }

  Future<void> signInWithGoogle() => _svc.signInWithGoogle();

  Future<void> savePhone(String phone) async {
    await _svc.savePhone(phone);
    await refresh();
  }

  Future<void> becomeDriver(String plate) async {
    await _svc.registerDriver(plate);
    await refresh();
  }

  Future<void> signOut() async {
    await _svc.signOut();
    _set(AuthStatus.signedOut, null);
  }

  void _set(AuthStatus s, UserProfile? p) {
    _status = s;
    _profile = p;
    notifyListeners();
  }
}
