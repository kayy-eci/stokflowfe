import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/form_bits.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final role = GoRouterState.of(context).uri.queryParameters['role'];
    await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
          expectedRole: role == 'staff' ? 'staff' : 'owner',
        );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider).currentState;
    final isLoading = authState is AuthLoading;
    final errorMessage = authState is AuthError ? authState.message : null;
    // Peran dibaca dari query agar satu halaman login bisa dipakai dua pintu.
    // Staff tidak melihat tautan daftar, dan akun owner ditolak di pintu staff.
    final role = GoRouterState.of(context).uri.queryParameters['role'];
    final isStaff = role == 'staff';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpace.x6,
              vertical: AppSpace.x8,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: AppTheme.maxWidth),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Ilustrasi khas layar masuk. Align dipakai supaya gambar
                    // tidak ikut melebar oleh crossAxisAlignment.stretch.
                    Align(
                      alignment: Alignment.center,
                      child: Image.asset(
                        'assets/images/login.png',
                        height: 176,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(height: AppSpace.x6),
                    Text(
                      isStaff ? 'Masuk sebagai staff' : 'Masuk sebagai owner',
                      style: AppType.headingLarge,
                    ),
                    const SizedBox(height: AppSpace.x2),
                    Text(
                      isStaff
                          ? 'Gunakan akun yang dibuat owner untuk melayani transaksi.'
                          : 'Gunakan akun owner untuk mengelola stok dan transaksi.',
                      style: AppType.bodyMedium,
                    ),
                    const SizedBox(height: AppSpace.x6),

                    const FieldLabel('Email'),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        hintText: 'nama@email.com',
                        prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';
                        if (email.isEmpty) return 'Email wajib diisi';
                        const emailRegex = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                        if (!RegExp(emailRegex).hasMatch(email)) {
                          return 'Format email tidak valid';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpace.x4),
                    const FieldLabel('Password'),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        hintText: 'Minimal 8 karakter',
                        prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                        suffixIcon: IconButton(
                          tooltip: _obscure
                              ? 'Tampilkan password'
                              : 'Sembunyikan password',
                          onPressed: () => setState(() => _obscure = !_obscure),
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if ((value ?? '').isEmpty) return 'Password wajib diisi';
                        return null;
                      },
                    ),
                    if (errorMessage != null) ...[
                      const SizedBox(height: AppSpace.x4),
                      ErrorBanner(message: errorMessage),
                    ],
                    const SizedBox(height: AppSpace.x6),
                    FilledButton(
                      onPressed: isLoading ? null : _submit,
                      child: isLoading
                          ? const ButtonSpinner()
                          : const Text('Masuk'),
                    ),
                    // Staff tidak punya halaman daftar: akun dibuat owner.
                    if (!isStaff) ...[
                      const SizedBox(height: AppSpace.x4),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text('Belum punya akun owner?', style: AppType.bodyMedium),
                          TextButton(
                            onPressed: () => context.go('/register'),
                            child: const Text('Daftar'),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpace.x4),
                    TextButton(
                      onPressed: () => context.go('/role'),
                      child: const Text('Ganti peran'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
