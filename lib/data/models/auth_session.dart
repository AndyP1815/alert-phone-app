import '../../core/utils/json_parsing.dart';

class AuthSession {
  const AuthSession({required this.accessToken, this.refreshToken});

  final String accessToken;
  final String? refreshToken;

  factory AuthSession.fromJson(Object? json) {
    final map = asJsonObject(json);
    final accessToken = asString(map['accessToken'] ?? map['access_token']);
    if (accessToken.isEmpty) {
      throw const FormatException('Missing access token.');
    }

    final refreshToken = asString(map['refreshToken'] ?? map['refresh_token']);

    return AuthSession(
      accessToken: accessToken,
      refreshToken: refreshToken.isEmpty ? null : refreshToken,
    );
  }
}
