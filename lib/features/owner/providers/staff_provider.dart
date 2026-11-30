import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/models/staff_member_model.dart';
import '../data/staff_service.dart';

String _msg(Object e) =>
    e is ApiException ? e.message : 'Tidak dapat menyambung ke server. Coba lagi.';

class StaffNotifier extends ChangeNotifier {
  StaffNotifier(this.service);
  final StaffService service;

  bool loading = false;
  String? error;
  bool get hasError => error != null;

  List<StaffMember> staff = [];

  Future<void> fetch() async {
    loading = true; error = null; notifyListeners();
    try {
      staff = await service.getStaff();
    } catch (e) {
      error = _msg(e);
    }
    loading = false; notifyListeners();
  }

  Future<bool> create({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final created = await service.createStaff(
        name: name,
        email: email,
        password: password,
      );
      staff = [...staff, created];
      notifyListeners();
      return true;
    } catch (e) {
      error = _msg(e);
      notifyListeners();
      return false;
    }
  }

  /// Ubah nama, reset password, atau aktif/nonaktifkan satu staff.
  /// Baris di list diganti dengan hasil server supaya status selalu akurat.
  Future<bool> update(
    int id, {
    String? name,
    String? password,
    bool? isActive,
  }) async {
    try {
      final saved = await service.updateStaff(
        id,
        name: name,
        password: password,
        isActive: isActive,
      );
      staff = [
        for (final s in staff) s.id == saved.id ? saved : s,
      ];
      notifyListeners();
      return true;
    } catch (e) {
      error = _msg(e);
      notifyListeners();
      return false;
    }
  }
}

final staffServiceProvider =
    Provider<StaffService>((ref) => StaffService(ref.read(apiClientProvider)));

final staffProvider = ChangeNotifierProvider<StaffNotifier>(
  (ref) => StaffNotifier(ref.read(staffServiceProvider)),
);
