import '../../core/utils/json_parsing.dart';

class AuthenticatedUser {
  const AuthenticatedUser({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
  });

  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;

  String get displayName {
    final name = '$firstName $lastName'.trim();
    return name.isEmpty ? username : name;
  }

  factory AuthenticatedUser.fromJson(Object? json) {
    final map = asJsonObject(json);
    return AuthenticatedUser(
      id: asInt(map['id']),
      username: asString(map['username']),
      email: asString(map['email']),
      firstName: asString(map['firstName'] ?? map['first_name']),
      lastName: asString(map['lastName'] ?? map['last_name']),
    );
  }
}
