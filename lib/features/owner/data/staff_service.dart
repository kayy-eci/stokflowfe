import '../../../core/network/api_client.dart';
import 'models/staff_member_model.dart';

/// Manajemen akun staff dari sisi owner.
class StaffService {
  StaffService(this.apiClient);
  final ApiClient apiClient;

  StaffMember _one(Map<String, dynamic> body) {
    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw ApiException(400, 'Respons backend tidak valid');
    }
    return StaffMember.fromJson(data);
  }

  Future<List<StaffMember>> getStaff() async {
    final body = await apiClient.get('/owner/staff');
    final data = body['data'];
    if (data is! List) return [];
    return data
        .map((e) => StaffMember.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// Backend memaksa role `staff` — endpoint ini tidak pernah membuat owner.
  Future<StaffMember> createStaff({
    required String name,
    required String email,
    required String password,
  }) async {
    return _one(await apiClient.post('/owner/staff', body: {
      'name': name,
      'email': email,
      'password': password,
    }));
  }

  /// Field null berarti tidak diubah. `password` hanya dikirim saat reset.
  Future<StaffMember> updateStaff(
    int id, {
    String? name,
    String? password,
    bool? isActive,
  }) async {
    return _one(await apiClient.patch('/owner/staff/$id', body: {
      'name': ?name,
      'password': ?password,
      'is_active': ?isActive,
    }));
  }
}
