import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_screen.dart';
import '../../../../core/widgets/app_tiles.dart';
import '../../../../core/widgets/form_bits.dart';
import '../../../../core/widgets/stat_card.dart';
import '../../../../core/widgets/state_view.dart';
import '../../data/models/staff_member_model.dart';
import '../../providers/staff_provider.dart';

/// Daftar akun staff dengan edit nama, reset password, dan aktif/nonaktif.
class StaffListScreen extends ConsumerStatefulWidget {
  const StaffListScreen({super.key});

  @override
  ConsumerState<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends ConsumerState<StaffListScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(staffProvider.notifier).fetch());
  }

  Future<void> _add() async {
    final created = await showDialog<bool>(
      context: context,
      builder: (_) => const _StaffDialog(),
    );
    if (created == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun staff dibuat')),
      );
    }
  }

  Future<void> _edit(StaffMember m) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _StaffDialog(member: m),
    );
    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data staff diperbarui')),
      );
    }
  }

  Future<void> _toggleActive(StaffMember m) async {
    final willDeactivate = m.isActive;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(willDeactivate ? 'Nonaktifkan staff?' : 'Aktifkan staff?'),
        content: Text(
          willDeactivate
              ? '${m.name} tidak akan bisa login lagi. Riwayat transaksinya tetap tersimpan.'
              : '${m.name} bisa login dan bertransaksi lagi.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(willDeactivate ? 'Nonaktifkan' : 'Aktifkan'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    final done = await ref
        .read(staffProvider.notifier)
        .update(m.id, isActive: !willDeactivate);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          done
              ? (willDeactivate ? 'Staff dinonaktifkan' : 'Staff diaktifkan')
              : (ref.read(staffProvider).error ?? 'Gagal memperbarui'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(staffProvider);
    final n = ref.read(staffProvider.notifier);
    final activeCount = s.staff.where((m) => m.isActive).length;

    return AppScreen(
      title: 'Staff',
      backTo: '/owner/more',
      actions: [
        AppIconButton(
          icon: Icons.refresh_rounded,
          tooltip: 'Segarkan',
          background: AppColors.card,
          color: AppColors.inkSoft,
          onTap: n.fetch,
        ),
      ],
      floatingActionButton: FloatingActionButton(
        tooltip: 'Tambah staff',
        onPressed: _add,
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.x4,
              AppSpace.x2,
              AppSpace.x4,
              AppSpace.x3,
            ),
            child: Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: 'Total staff',
                    value: '${s.staff.length}',
                    icon: Icons.people_alt_rounded,
                  ),
                ),
                const SizedBox(width: AppSpace.x3),
                Expanded(
                  child: StatCard(
                    label: 'Aktif',
                    value: '$activeCount',
                    supporting: '${s.staff.length - activeCount} nonaktif',
                    icon: Icons.verified_user_rounded,
                    tint: 1,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StateView(
              isLoading: s.loading && s.staff.isEmpty,
              isEmpty: s.staff.isEmpty,
              emptyIcon: Icons.people_outline_rounded,
              emptyMessage:
                  'Belum ada akun staff. Tambah lewat tombol + di bawah.',
              errorMessage: s.hasError && s.staff.isEmpty ? s.error : null,
              onRetry: n.fetch,
              child: RefreshIndicator(
                onRefresh: n.fetch,
                child: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpace.x4,
                    0,
                    AppSpace.x4,
                    AppSpace.x8 * 2,
                  ),
                  itemCount: s.staff.length,
                  itemBuilder: (_, i) {
                    final m = s.staff[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpace.x3),
                      child: AppListTile(
                        onTap: () => _edit(m),
                        leading: _Initials(name: m.name, active: m.isActive),
                        title: m.name,
                        subtitle: m.email,
                        titleTrailing: StatusChip(
                          m.isActive ? 'Aktif' : 'Nonaktif',
                          tone:
                              m.isActive ? ChipTone.success : ChipTone.neutral,
                        ),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Opsi staff',
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            size: 20,
                            color: AppColors.inkFaint,
                          ),
                          onSelected: (v) {
                            if (v == 'edit') _edit(m);
                            if (v == 'toggle') _toggleActive(m);
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'edit',
                              child: Text('Edit & reset password'),
                            ),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Text(
                                m.isActive ? 'Nonaktifkan' : 'Aktifkan',
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name, this.active = true});

  final String name;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final parts = name.trim().split(RegExp(r'\s+'));
    final initials = parts.isEmpty || parts.first.isEmpty
        ? '?'
        : (parts.length == 1
            ? parts.first.characters.take(2).toString()
            : parts[0].characters.first + parts[1].characters.first);
    return Container(
      height: 44,
      width: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: active ? AppColors.primarySoft : AppColors.field,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        initials.toUpperCase(),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: active ? AppColors.primary : AppColors.inkFaint,
        ),
      ),
    );
  }
}

/// Dialog tambah staff (member null) atau edit — nama & opsional reset
/// password. Status aktif diubah lewat menu di daftar, bukan di sini.
class _StaffDialog extends ConsumerStatefulWidget {
  const _StaffDialog({this.member});

  final StaffMember? member;

  @override
  ConsumerState<_StaffDialog> createState() => _StaffDialogState();
}

class _StaffDialogState extends ConsumerState<_StaffDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.member?.name ?? '');
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _saving = false;

  bool get _isEdit => widget.member != null;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final n = ref.read(staffProvider.notifier);
    final ok = _isEdit
        ? await n.update(
            widget.member!.id,
            name: _name.text.trim(),
            password: _password.text.isEmpty ? null : _password.text,
          )
        : await n.create(
            name: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
          );

    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ref.read(staffProvider).error ?? 'Gagal menyimpan'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(_isEdit ? 'Edit staff' : 'Tambah staff'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const FieldLabel('Nama'),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(hintText: 'Nama staff'),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: AppSpace.x3),
              if (!_isEdit) ...[
                const FieldLabel('Email'),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'nama@email.com'),
                  validator: (v) {
                    final email = v?.trim() ?? '';
                    if (email.isEmpty) return 'Email wajib diisi';
                    const re = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                    if (!RegExp(re).hasMatch(email)) {
                      return 'Format email tidak valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpace.x3),
              ] else ...[
                Text(
                  widget.member!.email,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpace.x3),
              ],
              FieldLabel(_isEdit ? 'Password baru (opsional)' : 'Password'),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(
                  hintText: _isEdit
                      ? 'Kosongkan bila tidak diubah'
                      : 'Minimal 8 karakter',
                ),
                validator: (v) {
                  final value = v ?? '';
                  // Saat edit, password boleh kosong = tidak diubah.
                  if (_isEdit && value.isEmpty) return null;
                  if (value.isEmpty) return 'Password wajib diisi';
                  if (value.length < 8) {
                    return 'Password minimal 8 karakter';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _saving ? null : _submit,
          child: _saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(_isEdit ? 'Simpan' : 'Buat akun'),
        ),
      ],
    );
  }
}
