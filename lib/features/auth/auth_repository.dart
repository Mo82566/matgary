import 'auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser> login({required String username, required String password});

  Future<bool> hasSession();

  Future<void> logout();
}
