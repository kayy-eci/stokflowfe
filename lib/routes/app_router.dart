import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/owner/presentation/screens/owner_home_screen.dart';
import '../features/staff/presentation/screens/staff_home_screen.dart';

/// Tentukan halaman tujuan redirect berdasarkan state autentikasi.
String? _redirect(GoRouterState state, AuthState authState) {
  final location = state.matchedLocation;

  final isPublic =
      location == '/login' || location == '/register';
  final isOwnerRoute = location.startsWith('/owner');
  final isStaffRoute = location.startsWith('/staff');

  // Belum login (atau sedang error) -> paksa ke login untuk route protected.
  if (authState is AuthInitial || authState is AuthError) {
    if (isOwnerRoute || isStaffRoute) {
      return '/login';
    }
    return null;
  }

  if (authState is AuthAuthenticated) {
    final isOwner = authState.user.role == 'owner';

    // Sudah login -> public route diarahkan ke home sesuai role.
    if (isPublic) {
      return isOwner ? '/owner/home' : '/staff/home';
    }

    // Staff tidak boleh akses route owner, dan sebaliknya.
    if (isOwnerRoute && !isOwner) {
      return '/staff/home';
    }
    if (isStaffRoute && isOwner) {
      return '/owner/home';
    }
  }

  return null;
}

/// Router utama dengan redirect berbasis state auth dari Riverpod.
final goRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.read(authProvider.notifier);

  return GoRouter(
    refreshListenable: authNotifier,
    initialLocation: '/login',
    redirect: (context, state) => _redirect(state, authNotifier.currentState),
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/owner/home',
        builder: (context, state) => const OwnerHomeScreen(),
      ),
      GoRoute(
        path: '/staff/home',
        builder: (context, state) => const StaffHomeScreen(),
      ),
    ],
  );
});
