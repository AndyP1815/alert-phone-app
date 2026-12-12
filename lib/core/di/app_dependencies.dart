import '../../data/repositories/post_repository.dart';
import '../../data/repositories/user_repository.dart';
import '../../data/services/auth_service.dart';
import '../network/api_client.dart';
import '../network/api_interceptor.dart';
import '../storage/token_storage.dart';

class AppDependencies {
  AppDependencies._({
    required this._apiClient,
    required this.authService,
    required this.postRepository,
    required this.userRepository,
  });

  factory AppDependencies.create({
    TokenStorage? tokenStorage,
    TokenRefreshStrategy? refreshStrategy,
    SessionExpiredCallback? onSessionExpired,
  }) {
    final storage = tokenStorage ?? SecureTokenStorage();
    final client = ApiClient(
      tokenStorage: storage,
      refreshStrategy: refreshStrategy,
      onSessionExpired: onSessionExpired,
    );

    return AppDependencies._(
      apiClient: client,
      authService: AuthService(client, storage),
      postRepository: PostRepository(client),
      userRepository: UserRepository(client),
    );
  }

  final ApiClient _apiClient;
  final AuthService authService;
  final PostRepository postRepository;
  final UserRepository userRepository;

  void dispose() => _apiClient.close();
}
