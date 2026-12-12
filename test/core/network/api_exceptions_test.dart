import 'package:alertphone/core/network/api_exceptions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _dioException({
  DioExceptionType type = DioExceptionType.badResponse,
  int? statusCode,
  Object? data,
}) {
  final requestOptions = RequestOptions(path: '/test');
  final response = statusCode == null
      ? null
      : Response<Object?>(
          requestOptions: requestOptions,
          statusCode: statusCode,
          data: data,
        );

  return DioException(
    requestOptions: requestOptions,
    type: type,
    response: response,
  );
}

void main() {
  group('ApiException.fromDioException', () {
    test('maps HTTP status codes to exhaustive exception types', () {
      expect(
        ApiException.fromDioException(
          _dioException(statusCode: 400, data: {'message': 'Bad request'}),
        ),
        isA<ValidationException>(),
      );
      expect(
        ApiException.fromDioException(_dioException(statusCode: 401)),
        isA<UnauthorizedException>(),
      );
      expect(
        ApiException.fromDioException(_dioException(statusCode: 403)),
        isA<ForbiddenException>(),
      );
      expect(
        ApiException.fromDioException(_dioException(statusCode: 404)),
        isA<NotFoundException>(),
      );
      expect(
        ApiException.fromDioException(_dioException(statusCode: 500)),
        isA<ServerException>(),
      );
      expect(
        ApiException.fromDioException(_dioException(statusCode: 503)),
        isA<ServerException>(),
      );
    });

    test('maps transport errors to friendly exception types', () {
      expect(
        ApiException.fromDioException(
          _dioException(type: DioExceptionType.connectionError),
        ),
        isA<NetworkException>(),
      );
      expect(
        ApiException.fromDioException(
          _dioException(type: DioExceptionType.receiveTimeout),
        ),
        isA<RequestTimeoutException>(),
      );
      expect(
        ApiException.fromDioException(
          _dioException(type: DioExceptionType.cancel),
        ),
        isA<RequestCancelledException>(),
      );
      expect(
        ApiException.fromDioException(
          _dioException(type: DioExceptionType.unknown),
        ),
        isA<UnexpectedApiException>(),
      );
    });

    test('preserves validation messages and field errors', () {
      final error = ApiException.fromDioException(
        _dioException(
          statusCode: 422,
          data: {
            'message': 'Please correct the highlighted fields.',
            'errors': {
              'email': ['Enter a valid email address.'],
              'password': ['Use at least 12 characters.'],
            },
          },
        ),
      );

      expect(error, isA<ValidationException>());
      expect(error.message, 'Please correct the highlighted fields.');
      expect(error.serverMessage, 'Please correct the highlighted fields.');
      expect(error.fieldErrors['email'], ['Enter a valid email address.']);
      expect(error.fieldErrors['password'], ['Use at least 12 characters.']);
    });

    test('drops HTML and server-error details from user-facing errors', () {
      final validationError = ApiException.fromDioException(
        _dioException(
          statusCode: 400,
          data: {'message': '<!DOCTYPE html><html>Internals</html>'},
        ),
      );

      expect(validationError, isA<ValidationException>());
      expect(validationError.serverMessage, isNull);
      expect(validationError.message, isNot(contains('DOCTYPE')));
      expect(validationError.toString(), isNot(contains('DioException')));
      expect(validationError.toString(), validationError.message);

      final serverError = ApiException.fromDioException(
        _dioException(
          statusCode: 500,
          data: {'message': 'SQLSTATE connection failure'},
        ),
      );

      expect(serverError, isA<ServerException>());
      expect(serverError.serverMessage, isNull);
      expect(serverError.message, isNot(contains('SQLSTATE')));
    });

    test('has only explicit exception categories', () {
      expect(_category(const ValidationException()), 'validation');
      expect(_category(const UnauthorizedException()), 'unauthorized');
      expect(_category(const ForbiddenException()), 'forbidden');
      expect(_category(const NotFoundException()), 'not-found');
      expect(_category(const RequestTimeoutException()), 'timeout');
      expect(_category(const NetworkException()), 'network');
      expect(_category(const RateLimitException()), 'rate-limit');
      expect(_category(const ServerException()), 'server');
      expect(_category(const RequestCancelledException()), 'cancelled');
      expect(_category(const ResponseParseException()), 'parse');
      expect(_category(const UnexpectedApiException()), 'unexpected');
    });
  });
}

String _category(ApiException error) {
  return switch (error) {
    ValidationException() => 'validation',
    UnauthorizedException() => 'unauthorized',
    ForbiddenException() => 'forbidden',
    NotFoundException() => 'not-found',
    RequestTimeoutException() => 'timeout',
    NetworkException() => 'network',
    RateLimitException() => 'rate-limit',
    ServerException() => 'server',
    RequestCancelledException() => 'cancelled',
    ResponseParseException() => 'parse',
    UnexpectedApiException() => 'unexpected',
  };
}
