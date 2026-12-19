import '../../../../core/storage/token_storage.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_response.dart';

class AuthRepositoryImpl {
  AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDataSource,
    required TokenStorage tokenStorage,
  }) : _remoteDataSource = remoteDataSource,
       _tokenStorage = tokenStorage;

  final AuthRemoteDataSource _remoteDataSource;
  final TokenStorage _tokenStorage;

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final result = await _remoteDataSource.login(
      email: email,
      password: password,
    );
    await _tokenStorage.saveSession(
      token: result.token,
      userId: result.userId,
      name: result.name,
      email: result.email,
      role: result.role,
    );
    return result;
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) {
    return _remoteDataSource.register(
      name: name,
      email: email,
      password: password,
    );
  }

  Future<void> logout() => _tokenStorage.clearSession();
  Future<void> updateStoredName(String name) => _tokenStorage.updateName(name);

  Future<AuthResponse?> restoreSession() async {
    final token = await _tokenStorage.getToken();

    if (token == null || token.isEmpty) {
      return null;
    }
    final userId = await _tokenStorage.getUserId();
    final name = await _tokenStorage.getName();
    final email = await _tokenStorage.getEmail();
    final role = await _tokenStorage.getRole();

    if (userId == null || name == null || email == null || role == null) {
      await logout();
      return null;
    }
    return AuthResponse(
      token: token,
      userId: userId,
      name: name,
      email: email,
      role: role,
    );
  }
}
