import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/storage/local_storage.dart';
import '../auth_repository.dart';
import '../auth_user.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this._apiClient, required this._storage});

  static const _tokenKey = 'auth_token';

  final ApiClient _apiClient;
  final LocalStorage _storage;

  @override
  Future<AuthUser> login({
    required String username,
    required String password,
  }) async {
    final response = await _apiClient.post(
      '/auth/login',
      body: {'username': username, 'password': password},
    );
    final token = response['accessToken'];
    if (token is! String || token.isEmpty) {
      throw const ApiException('The server did not return an auth token.');
    }

    final user = AuthUser.fromJson(response);
    await _storage.writeString(_tokenKey, token);
    return user;
  }

  @override
  Future<bool> hasSession() async {
    final token = await _storage.readString(_tokenKey);
    return token != null && token.isNotEmpty;
  }

  @override
  Future<void> logout() async {
    await _storage.remove(_tokenKey);
  }
}
