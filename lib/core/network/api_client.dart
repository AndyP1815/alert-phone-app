import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../storage/token_storage.dart';
import 'api_exceptions.dart';
import 'api_interceptor.dart';
import 'api_response.dart';

class ApiClient {
  ApiClient({
    required TokenStorage tokenStorage,
    Dio? dio,
    String? baseUrl,
    Duration? connectTimeout,
    Duration? receiveTimeout,
    Duration? sendTimeout,
    bool? enableLogging,
    TokenRefreshStrategy? refreshStrategy,
    SessionExpiredCallback? onSessionExpired,
  }) : _dio = dio ?? Dio() {
    _dio.options = BaseOptions(
      baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
      connectTimeout: connectTimeout ?? AppConfig.connectTimeout,
      receiveTimeout: receiveTimeout ?? AppConfig.receiveTimeout,
      sendTimeout: sendTimeout ?? AppConfig.sendTimeout,
      responseType: ResponseType.json,
      contentType: Headers.jsonContentType,
      headers: Map<String, String>.from(AppConfig.defaultHeaders),
      validateStatus: (status) =>
          status != null && status >= 200 && status <= 299,
    );

    _dio.interceptors.addAll([
      if (enableLogging ?? AppConfig.enableNetworkLogging)
        const LoggingInterceptor(),
      AuthInterceptor(
        dio: _dio,
        tokenStorage: tokenStorage,
        refreshStrategy: refreshStrategy,
        onSessionExpired: onSessionExpired,
      ),
      const ApiErrorInterceptor(),
    ]);
  }

  final Dio _dio;

  Future<ApiResponse<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(Object? json) decoder,
  }) {
    return _request<T>(
      path,
      method: 'GET',
      queryParameters: queryParameters,
      headers: headers,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(Object? json) decoder,
  }) {
    return _request<T>(
      path,
      method: 'POST',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(Object? json) decoder,
  }) {
    return _request<T>(
      path,
      method: 'PUT',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(Object? json) decoder,
  }) {
    return _request<T>(
      path,
      method: 'PATCH',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      decoder: decoder,
    );
  }

  Future<ApiResponse<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(Object? json) decoder,
  }) {
    return _request<T>(
      path,
      method: 'DELETE',
      data: data,
      queryParameters: queryParameters,
      headers: headers,
      cancelToken: cancelToken,
      skipAuth: skipAuth,
      decoder: decoder,
    );
  }

  void close({bool force = false}) => _dio.close(force: force);

  Future<ApiResponse<T>> _request<T>(
    String path, {
    required String method,
    Object? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
    bool skipAuth = false,
    required T Function(Object? json) decoder,
  }) async {
    try {
      final response = await _dio.request<dynamic>(
        path,
        data: data,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: Options(
          method: method,
          headers: headers,
          extra: {
            AuthInterceptor.skipAuthKey: skipAuth,
            AuthInterceptor.disableAuthRetryKey: skipAuth,
          },
        ),
      );

      final decoded = _decode(response.data, decoder);
      return ApiSuccess<T>(data: decoded, statusCode: response.statusCode);
    } on DioException catch (error) {
      final mappedError = error.error is ApiException
          ? error.error! as ApiException
          : ApiException.fromDioException(error);

      return ApiFailure<T>(
        error: mappedError,
        statusCode: mappedError.statusCode ?? error.response?.statusCode,
      );
    } on ApiException catch (error) {
      return ApiFailure<T>(error: error, statusCode: error.statusCode);
    } catch (_) {
      return ApiFailure<T>(error: const ResponseParseException());
    }
  }

  T _decode<T>(Object? json, T Function(Object? json) decoder) {
    try {
      return decoder(json);
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ResponseParseException();
    }
  }
}
