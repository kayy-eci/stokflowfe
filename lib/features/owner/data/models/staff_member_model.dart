import '../../../../core/utils/json.dart';

/// Akun staff dari `GET /owner/staff`.
class StaffMember {
  StaffMember({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.isActive,
    this.createdAt,
  });

  final int id;
  final String name;
  final String email;
  final String role;
  final bool isActive;
  final DateTime? createdAt;

  factory StaffMember.fromJson(Map<String, dynamic> json) {
    return StaffMember(
      id: asInt(json['id']),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'staff',
      // Backend lama belum mengirim is_active; anggap aktif.
      isActive: json['is_active'] != false,
      createdAt: asDateTime(json['created_at']),
    );
  }
}
