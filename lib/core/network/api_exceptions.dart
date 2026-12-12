import 'package:dio/dio.dart';

sealed class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.serverMessage,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final String? serverMessage;
  final Map<String, List<String>> fieldErrors;

  @override
  String toString() => message;

  static ApiException fromDioException(DioException exception) {
    final statusCode = exception.response?.statusCode;
    final serverMessage = _extractServerMessage(exception.response?.data);
    final fieldErrors = _extractFieldErrors(exception.response?.data);

    return switch (exception.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.transformTimeout => const RequestTimeoutException(),
      DioExceptionType.badCertificate => const NetworkException(
        message:
            'A secure connection could not be established. Please try again.',
      ),
      DioExceptionType.connectionError => const NetworkException(),
      DioExceptionType.cancel => const RequestCancelledException(),
      DioExceptionType.badResponse => _fromStatusCode(
        statusCode,
        serverMessage: serverMessage,
        fieldErrors: fieldErrors,
      ),
      DioExceptionType.unknown => const UnexpectedApiException(),
    };
  }

  static ApiException _fromStatusCode(
    int? statusCode, {
    String? serverMessage,
    Map<String, List<String>> fieldErrors = const {},
  }) {
    return switch (statusCode) {
      400 || 422 => ValidationException(
        message:
            serverMessage ??
            'Please check the information you entered and try again.',
        statusCode: statusCode,
        serverMessage: serverMessage,
        fieldErrors: fieldErrors,
      ),
      401 => UnauthorizedException(statusCode: statusCode),
      403 => ForbiddenException(statusCode: statusCode),
      404 => NotFoundException(statusCode: statusCode),
      408 => RequestTimeoutException(statusCode: statusCode),
      429 => RateLimitException(statusCode: statusCode),
      final code? when code >= 500 => ServerException(statusCode: code),
      _ => UnexpectedApiException(statusCode: statusCode),
    };
  }

  static String? _extractServerMessage(Object? data) {
    if (data is! Map) {
      return null;
    }

    for (final key in const ['message', 'error', 'detail', 'title']) {
      final value = data[key];
      if (value is String) {
        return _sanitizeMessage(value);
      }
      if (value is Map) {
        final nested = _sanitizeMessage(value['message']);
        if (nested != null) {
          return nested;
        }
      }
    }

    return null;
  }

  static Map<String, List<String>> _extractFieldErrors(Object? data) {
    if (data is! Map) {
      return const {};
    }

    final rawErrors = data['errors'] ?? data['fieldErrors'];
    if (rawErrors is Map) {
      final result = <String, List<String>>{};
      for (final entry in rawErrors.entries) {
        final messages = _messageList(entry.value);
        if (messages.isNotEmpty) {
          result[entry.key.toString()] = messages;
        }
      }
      return result;
    }

    if (rawErrors is List) {
      final result = <String, List<String>>{};
      for (final entry in rawErrors) {
        if (entry is! Map) {
          continue;
        }
        final field = entry['field'] ?? entry['name'] ?? entry['path'];
        final message = _sanitizeMessage(entry['message']);
        if (field == null || message == null) {
          continue;
        }
        result.putIfAbsent(field.toString(), () => []).add(message);
      }
      return result;
    }

    return const {};
  }

  static List<String> _messageList(Object? value) {
    final values = switch (value) {
      final String message => [message],
      final List<Object?> messages => messages.whereType<String>().toList(),
      _ => const <String>[],
    };

    return values
        .map(_sanitizeMessage)
        .whereType<String>()
        .take(5)
        .toList(growable: false);
  }

  static String? _sanitizeMessage(Object? value) {
    if (value is! String) {
      return null;
    }

    var message = value.trim();
    if (message.isEmpty) {
      return null;
    }

    final lowerCase = message.toLowerCase();
    if (lowerCase.contains('<html') || lowerCase.contains('<!doctype')) {
      return null;
    }

    if (message.length > 300) {
      message = '${message.substring(0, 297)}...';
    }

    return message;
  }
}

final class ValidationException extends ApiException {
  const ValidationException({
    super.message = 'Please check the information you entered and try again.',
    super.statusCode = 400,
    super.serverMessage,
    super.fieldErrors = const {},
  });
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException({
    super.message = 'Your session has expired. Please sign in again.',
    super.statusCode = 401,
    super.serverMessage,
  });
}

final class ForbiddenException extends ApiException {
  const ForbiddenException({
    super.message = 'You do not have permission to perform this action.',
    super.statusCode = 403,
    super.serverMessage,
  });
}

final class NotFoundException extends ApiException {
  const NotFoundException({
    super.message = 'The requested resource could not be found.',
    super.statusCode = 404,
    super.serverMessage,
  });
}

final class RequestTimeoutException extends ApiException {
  const RequestTimeoutException({
    super.message = 'The request timed out. Please try again.',
    super.statusCode,
    super.serverMessage,
  });
}

final class NetworkException extends ApiException {
  const NetworkException({
    super.message =
        'Unable to connect. Check your internet connection and try again.',
    super.statusCode,
    super.serverMessage,
  });
}

final class RateLimitException extends ApiException {
  const RateLimitException({
    super.message = 'Too many requests. Please wait and try again.',
    super.statusCode = 429,
    super.serverMessage,
  });
}

final class ServerException extends ApiException {
  const ServerException({
    super.message = 'Something went wrong on our end. Please try again later.',
    super.statusCode,
    super.serverMessage,
  });
}

final class RequestCancelledException extends ApiException {
  const RequestCancelledException({
    super.message = 'The request was cancelled.',
  });
}

final class ResponseParseException extends ApiException {
  const ResponseParseException({
    super.message = 'We could not read the server response. Please try again.',
  });
}

final class UnexpectedApiException extends ApiException {
  const UnexpectedApiException({
    super.message = 'An unexpected error occurred. Please try again.',
    super.statusCode,
    super.serverMessage,
  });
}
