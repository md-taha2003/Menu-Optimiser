import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/auth_service.dart';
import '../utils/app_exception.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._service) : _session = _service.currentSession {
    _subscription = _service.authStateChanges.listen((state) {
      _session = state.session;
      notifyListeners();
    });
  }

  final AuthService _service;
  late final StreamSubscription<AuthState> _subscription;
  Session? _session;
  bool _isLoading = false;
  String? _error;

  Session? get session => _session;
  bool get isAuthenticated => _session != null;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      await _service.signIn(email: email, password: password);
      _error = null;
      return true;
    } catch (error) {
      _error = readableError(error);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await _service.signOut();
      _error = null;
    } catch (error) {
      _error = readableError(error);
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
