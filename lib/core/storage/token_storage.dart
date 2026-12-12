import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class TokenStorage {
  Future<String?> readAccessToken();

  Future<String?> readRefreshToken();

  Future<void> saveAccessToken(String token);

  Future<void> saveRefreshToken(String? token);

  Future<void> saveTokens({required String accessToken, String? refreshToken});

  Future<void> clearTokens();
}

class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(
              storageNamespace: 'alertphone_secure_tokens',
            ),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock_this_device,
            ),
          );

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';

  final FlutterSecureStorage _storage;

  String? _accessToken;
  String? _refreshToken;
  bool _accessTokenLoaded = false;
  bool _refreshTokenLoaded = false;

  @override
  Future<String?> readAccessToken() async {
    if (!_accessTokenLoaded) {
      _accessToken = await _storage.read(key: _accessTokenKey);
      _accessTokenLoaded = true;
    }
    return _accessToken;
  }

  @override
  Future<String?> readRefreshToken() async {
    if (!_refreshTokenLoaded) {
      _refreshToken = await _storage.read(key: _refreshTokenKey);
      _refreshTokenLoaded = true;
    }
    return _refreshToken;
  }

  @override
  Future<void> saveAccessToken(String token) async {
    await _storage.write(key: _accessTokenKey, value: token);
    _accessToken = token;
    _accessTokenLoaded = true;
  }

  @override
  Future<void> saveRefreshToken(String? token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
    _refreshToken = token;
    _refreshTokenLoaded = true;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    await saveAccessToken(accessToken);
    await saveRefreshToken(refreshToken);
  }

  @override
  Future<void> clearTokens() async {
    _resetCache();
    try {
      await Future.wait([
        _storage.delete(key: _accessTokenKey),
        _storage.delete(key: _refreshTokenKey),
      ]);
    } finally {
      _resetCache();
    }
  }

  void _resetCache() {
    _accessToken = null;
    _refreshToken = null;
    _accessTokenLoaded = true;
    _refreshTokenLoaded = true;
  }
}
