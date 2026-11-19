import '../../../core/network/api_client.dart';

/// Data user yang tersimpan setelah login/register.
class AuthUser {
  AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.createdAt,
    this.updatedAt,
  });

  final int id;
  final String name;
  final String email;
  final String role;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'staff',
      createdAt: _toDateTime(json['created_at']),
      updatedAt: _toDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'created_at': createdAt?.toIso8601String(),
        'updated_at': updatedAt?.toIso8601String(),
      };

  static DateTime? _toDateTime(Object? value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt() * 1000);
    return DateTime.tryParse(value.toString());
  }
}

/// Session yang berisi user dan token setelah login/register berhasil.
class AuthSession {
  AuthSession({required this.user, required this.token});

  final AuthUser user;
  final String token;
}

/// Service yang berkomunikasi dengan endpoint auth backend.
/// Register khusus untuk Owner, jadi role dikirim langsung sebagai "owner".
class AuthService {
  AuthService(this.apiClient);

  final ApiClient apiClient;

  Future<AuthSession> login(String email, String password) async {
    final body = await apiClient.post('/users/auth/login', body: {
      'email': email,
      'password': password,
    });

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(400, 'Respons backend tidak valid');
    }

    return AuthSession(
      user: AuthUser.fromJson(Map<String, dynamic>.from(data['user'])),
      token: data['token']?.toString() ?? '',
    );
  }

  Future<AuthSession> register(String name, String email, String password) async {
    final body = await apiClient.post('/users', body: {
      'name': name,
      'email': email,
      'password': password,
      'role': 'owner',
    });

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(400, 'Respons backend tidak valid');
    }

    return AuthSession(
      user: AuthUser.fromJson(Map<String, dynamic>.from(data['user'])),
      token: data['token']?.toString() ?? '',
    );
  }
}
