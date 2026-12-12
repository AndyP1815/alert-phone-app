import 'package:alertphone/core/network/api_response.dart';
import 'package:alertphone/data/models/authenticated_user.dart';
import 'package:alertphone/data/repositories/user_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_test_helpers.dart';

void main() {
  test(
    'UserRepository sends an authenticated request and parses the user',
    () async {
      final adapter = FakeHttpClientAdapter((request) async {
        if (request.headers['Authorization'] != 'Bearer access-token') {
          return jsonResponse({'message': 'Unauthorized'}, statusCode: 401);
        }
        return jsonResponse({
          'id': 1,
          'username': 'emilys',
          'email': 'emily@example.com',
          'firstName': 'Emily',
          'lastName': 'Johnson',
        });
      });
      final tokenStorage = FakeTokenStorage(accessToken: 'access-token');
      final client = createApiClient(adapter, tokenStorage: tokenStorage);
      final repository = UserRepository(client);

      final response = await repository.fetchCurrentUser();

      expect(response, isA<ApiSuccess<AuthenticatedUser>>());
      final user = (response as ApiSuccess<AuthenticatedUser>).data;
      expect(user.username, 'emilys');
      expect(user.displayName, 'Emily Johnson');
      expect(adapter.requests.single.uri.path, '/auth/me');
      expect(
        adapter.requests.single.headers['Authorization'],
        'Bearer access-token',
      );

      client.close();
    },
  );
}
