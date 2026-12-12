import 'api_exceptions.dart';

sealed class ApiResponse<T> {
  const ApiResponse({this.statusCode});

  final int? statusCode;

  bool get isSuccess => this is ApiSuccess<T>;
}

final class ApiSuccess<T> extends ApiResponse<T> {
  const ApiSuccess({required this.data, super.statusCode});

  final T data;
}

final class ApiFailure<T> extends ApiResponse<T> {
  const ApiFailure({required this.error, super.statusCode});

  final ApiException error;
}
