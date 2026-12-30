import 'package:flutter/foundation.dart';

import '../auth_repository.dart';
import '../auth_user.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this._repository);

  final AuthRepository _repository;

  AuthUser? _user;
  String? _errorMessage;
  bool _isCheckingSession = true;
  bool _isLoading = false;

  AuthUser? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isCheckingSession => _isCheckingSession;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null || _hasRestoredSession;

  bool _hasRestoredSession = false;

  Future<void> initialize() async {
    try {
      _hasRestoredSession = await _repository.hasSession();
    } on Exception catch (error) {
      _errorMessage = 'Could not restore your session: $error';
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  Future<void> login({
    required String username,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _user = await _repository.login(username: username, password: password);
      _hasRestoredSession = false;
    } on Exception catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    _errorMessage = null;
    try {
      await _repository.logout();
      _user = null;
      _hasRestoredSession = false;
    } on Exception catch (error) {
      _errorMessage = 'Could not log out: $error';
    }
    notifyListeners();
  }
}
