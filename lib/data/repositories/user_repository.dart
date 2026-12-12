import 'package:dio/dio.dart';

import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/network/api_response.dart';
import '../models/authenticated_user.dart';

class UserRepository {
  const UserRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<ApiResponse<AuthenticatedUser>> fetchCurrentUser({
    CancelToken? cancelToken,
  }) {
    return _apiClient.get<AuthenticatedUser>(
      ApiEndpoints.currentUser,
      cancelToken: cancelToken,
      decoder: AuthenticatedUser.fromJson,
    );
  }
}
