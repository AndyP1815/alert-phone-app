class ApiEndpoints {
  ApiEndpoints._();

  static const String posts = '/posts';
  static const String searchPosts = '$posts/search';
  static const String addPost = '$posts/add';

  static String post(Object id) => '$posts/$id';

  static const String login = '/auth/login';
  static const String currentUser = '/auth/me';
  static const String refreshToken = '/auth/refresh';
}
