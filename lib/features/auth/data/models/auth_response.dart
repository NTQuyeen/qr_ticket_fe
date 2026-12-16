class AuthResponse {
  const AuthResponse({
    required this.token,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
  });

  final String token;
  final int userId;
  final String name;
  final String email;
  final String role;

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    final rawUserId = json['userId'];

    final int? parsedUserId = rawUserId is int
        ? rawUserId
        : int.tryParse(rawUserId?.toString() ?? '');

    if (json['token'] is! String ||
        parsedUserId == null ||
        json['name'] is! String ||
        json['email'] is! String ||
        json['role'] is! String) {
      throw const FormatException('Dữ liệu trả về không đúng định dạng');
    }
    return AuthResponse(
      token: json['token'] as String,
      userId: parsedUserId,
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );
  }
}
