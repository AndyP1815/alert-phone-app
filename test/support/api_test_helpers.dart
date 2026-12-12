import 'dart:convert';
import 'dart:typed_data';

import 'package:alertphone/core/network/api_client.dart';
import 'package:alertphone/core/network/api_interceptor.dart';
import 'package:alertphone/core/storage/token_storage.dart';
import 'package:dio/dio.dart';

typedef FetchHandler = Future<ResponseBody> Function(RequestOptions request);

class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this._onFetch);

  final FetchHandler _onFetch;
  final List<RequestOptions> requests = [];

  int get callCount => requests.length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    requests.add(options);
    return _onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

class FakeTokenStorage implements TokenStorage {
  FakeTokenStorage({this.accessToken, this.refreshToken});

  String? accessToken;
  String? refreshToken;
  int clearCount = 0;

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<String?> readRefreshToken() async => refreshToken;

  @override
  Future<void> saveAccessToken(String token) async {
    accessToken = token;
  }

  @override
  Future<void> saveRefreshToken(String? token) async {
    refreshToken = token;
  }

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
    clearCount++;
  }
}

class FakeRefreshStrategy implements TokenRefreshStrategy {
  FakeRefreshStrategy(this._onRefresh);

  final Future<String?> Function() _onRefresh;
  int callCount = 0;

  @override
  Future<String?> refreshAccessToken() {
    callCount++;
    return _onRefresh();
  }
}

ResponseBody jsonResponse(Object? body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );
}

ApiClient createApiClient(
  FakeHttpClientAdapter adapter, {
  FakeTokenStorage? tokenStorage,
  TokenRefreshStrategy? refreshStrategy,
  SessionExpiredCallback? onSessionExpired,
}) {
  return ApiClient(
    tokenStorage: tokenStorage ?? FakeTokenStorage(),
    dio: Dio()..httpClientAdapter = adapter,
    baseUrl: 'https://api.test',
    connectTimeout: const Duration(seconds: 5),
    receiveTimeout: const Duration(seconds: 5),
    sendTimeout: const Duration(seconds: 5),
    enableLogging: false,
    refreshStrategy: refreshStrategy,
    onSessionExpired: onSessionExpired,
  );
}
