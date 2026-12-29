class AdminUser {
  const AdminUser({
    required this.id,
    required this.username,
    required this.fullName,
  });

  final int id;
  final String username;
  final String fullName;

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String? ?? '',
      fullName: json['full_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'full_name': fullName,
      };
}

class AuthSession {
  const AuthSession({
    required this.token,
    required this.admin,
  });

  final String token;
  final AdminUser admin;
}
