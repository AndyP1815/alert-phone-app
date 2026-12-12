// ignore_for_file: prefer_initializing_formals

import 'dart:developer' as developer;

import 'package:dio/dio.dart';

import '../../core/storage/token_storage.dart';
import '../../core/utils/redaction.dart';
import 'api_endpoints.dart';
import 'api_exceptions.dart';

typedef SessionExpiredCallback = void Function();

abstract interface class TokenRefreshStrategy {
  /// Returns a new access token, or `null` when the session cannot be renewed.
  ///
  /// Implementations are responsible for persisting any rotated tokens.
  Future<String?> refreshAccessToken();
}

class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required TokenStorage tokenStorage,
    TokenRefreshStrategy? refreshStrategy,
    SessionExpiredCallback? onSessionExpired,
    Set<String> nonRetryPaths = const {
      ApiEndpoints.login,
      ApiEndpoints.refreshToken,
    },
  }) : _dio = dio,
       _tokenStorage = tokenStorage,
       _refreshStrategy = refreshStrategy,
       _onSessionExpired = onSessionExpired,
       _nonRetryPaths = nonRetryPaths;

  static const String skipAuthKey = 'skipAuth';
  static const String disableAuthRetryKey = 'disableAuthRetry';
  static const String retriedKey = 'authRetryAttempted';
  static const String tokenAttachedKey = 'authTokenAttached';

  static const String _authorizationHeader = 'Authorization';

  final Dio _dio;
  final TokenStorage _tokenStorage;
  final TokenRefreshStrategy? _refreshStrategy;
  final SessionExpiredCallback? _onSessionExpired;
  final Set<String> _nonRetryPaths;

  Future<String?>? _refreshFuture;
  bool _sessionExpiredNotified = false;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final skipAuth = options.extra[skipAuthKey] == true;

    if (skipAuth) {
      _removeAuthorizationHeader(options);
      handler.next(options);
      return;
    }

    if (options.extra[retriedKey] == true) {
      handler.next(options);
      return;
    }

    try {
      final token = await _tokenStorage.readAccessToken();
      if (token != null && token.trim().isNotEmpty) {
        options.headers[_authorizationHeader] = 'Bearer $token';
        options.extra[tokenAttachedKey] = true;
        _sessionExpiredNotified = false;
      }
      handler.next(options);
    } catch (_) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          error: const UnexpectedApiException(
            message: 'Unable to access stored credentials. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final isAuthenticatedRequest = options.extra[tokenAttachedKey] == true;
    final skipAuth = options.extra[skipAuthKey] == true;
    final retryDisabled = options.extra[disableAuthRetryKey] == true;

    if (!isUnauthorized ||
        skipAuth ||
        !isAuthenticatedRequest ||
        _isNonRetryPath(options)) {
      handler.next(err);
      return;
    }

    if (retryDisabled || options.extra[retriedKey] == true) {
      await _expireSession();
      handler.next(err);
      return;
    }

    final refreshStrategy = _refreshStrategy;
    if (refreshStrategy == null) {
      await _expireSession();
      handler.next(err);
      return;
    }

    final refreshedToken = await _refreshAccessToken();
    if (refreshedToken == null || refreshedToken.isEmpty) {
      await _expireSession();
      handler.next(err);
      return;
    }

    final retryOptions = options
      ..headers[_authorizationHeader] = 'Bearer $refreshedToken'
      ..extra[retriedKey] = true
      ..extra[tokenAttachedKey] = true;

    try {
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      if (retryError.response?.statusCode == 401) {
        await _expireSession();
      }
      handler.next(retryError);
    } catch (_) {
      await _expireSession();
      handler.next(err);
    }
  }

  bool _isNonRetryPath(RequestOptions options) {
    final path = options.uri.path;
    return _nonRetryPaths.any(
      (candidate) => path.endsWith(candidate) || options.path == candidate,
    );
  }

  Future<String?> _refreshAccessToken() {
    return _refreshFuture ??= _performRefresh().whenComplete(() {
      _refreshFuture = null;
    });
  }

  Future<String?> _performRefresh() async {
    try {
      return await _refreshStrategy!.refreshAccessToken();
    } catch (_) {
      return null;
    }
  }

  Future<void> _expireSession() async {
    if (_sessionExpiredNotified) {
      return;
    }
    _sessionExpiredNotified = true;

    try {
      await _tokenStorage.clearTokens();
    } catch (_) {
      // The session still expires even if secure storage cleanup fails.
    }

    _onSessionExpired?.call();
  }

  void _removeAuthorizationHeader(RequestOptions options) {
    options.headers.removeWhere(
      (key, _) => key.toLowerCase() == 'authorization',
    );
    options.extra.remove(tokenAttachedKey);
  }
}

class LoggingInterceptor extends Interceptor {
  const LoggingInterceptor({this.maxBodyLength = 1200});

  static const String _startTimeKey = 'requestStartedAt';

  final int maxBodyLength;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startTimeKey] = DateTime.now().microsecondsSinceEpoch;
    developer.log(
      'Request -> ${options.method} ${describeRedactedUri(options.uri)}',
      name: 'ApiClient',
    );

    if (options.headers.isNotEmpty) {
      developer.log(
        'Request headers: ${formatForLog(redactHeaders(options.headers), maxLength: maxBodyLength)}',
        name: 'ApiClient',
      );
    }

    if (options.data != null) {
      developer.log(
        'Request body: ${formatForLog(redactBody(options.data), maxLength: maxBodyLength)}',
        name: 'ApiClient',
      );
    }

    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    developer.log(
      'Response <- ${response.statusCode} ${response.requestOptions.method} '
      '${describeRedactedUri(response.requestOptions.uri)} '
      '(${_duration(response.requestOptions)}ms)',
      name: 'ApiClient',
    );

    if (response.data != null) {
      developer.log(
        'Response body: ${formatForLog(redactBody(response.data), maxLength: maxBodyLength)}',
        name: 'ApiClient',
      );
    }

    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    developer.log(
      'Request failed: ${err.type.name} '
      '${err.response?.statusCode ?? '-'} '
      '${err.requestOptions.method} '
      '${describeRedactedUri(err.requestOptions.uri)} '
      '(${_duration(err.requestOptions)}ms)',
      name: 'ApiClient',
    );

    handler.next(err);
  }

  int _duration(RequestOptions options) {
    final startedAt = options.extra[_startTimeKey];
    if (startedAt is! int) {
      return 0;
    }
    final elapsed = DateTime.now().microsecondsSinceEpoch - startedAt;
    return elapsed ~/ Duration.microsecondsPerMillisecond;
  }
}

class ApiErrorInterceptor extends Interceptor {
  const ApiErrorInterceptor();

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.error is ApiException) {
      handler.next(err);
      return;
    }

    handler.next(err.copyWith(error: ApiException.fromDioException(err)));
  }
}
