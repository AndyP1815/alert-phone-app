import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_exceptions.dart';
import '../../core/network/api_response.dart';
import '../../core/storage/token_storage.dart';
import '../models/auth_session.dart';

class AuthService {
  const AuthService(this._apiClient, this._tokenStorage);

  final ApiClient _apiClient;
  final TokenStorage _tokenStorage;

  /// The login response shape is specific to the configured backend.
  /// Update this mapping when a real authentication contract is available.
  Future<ApiResponse<AuthSession>> login({
    required String username,
    required String password,
  }) async {
    final response = await _apiClient.post<AuthSession>(
      ApiEndpoints.login,
      data: {'username': username, 'password': password},
      skipAuth: true,
      decoder: AuthSession.fromJson,
    );

    if (response case ApiSuccess<AuthSession>(:final data)) {
      try {
        await _tokenStorage.saveTokens(
          accessToken: data.accessToken,
          refreshToken: data.refreshToken,
        );
      } catch (_) {
        try {
          await _tokenStorage.clearTokens();
        } catch (_) {
          // Best-effort cleanup of any partially persisted session.
        }
        return const ApiFailure<AuthSession>(
          error: UnexpectedApiException(
            message: 'The session could not be stored securely. Try again.',
          ),
        );
      }
    }

    return response;
  }

  Future<bool> hasSession() async {
    final token = await _tokenStorage.readAccessToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() => _tokenStorage.clearTokens();
}
