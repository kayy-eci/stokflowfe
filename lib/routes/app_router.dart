import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/role_selection_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/auth/providers/onboarding_provider.dart';
import '../features/owner/presentation/screens/category_list_screen.dart';
import '../features/owner/presentation/screens/more_screen.dart';
import '../features/owner/presentation/screens/owner_home_screen.dart';
import '../features/owner/presentation/screens/owner_order_detail_screen.dart';
import '../features/owner/presentation/screens/plans_screen.dart';
import '../features/owner/presentation/screens/product_detail_screen.dart';
import '../features/owner/presentation/screens/product_form_screen.dart';
import '../features/owner/presentation/screens/product_list_screen.dart';
import '../features/owner/presentation/screens/reports_screen.dart';
import '../features/owner/presentation/screens/staff_list_screen.dart';
import '../features/owner/presentation/screens/stock_screen.dart';
import '../features/staff/data/order_model.dart';
import '../features/staff/presentation/screens/account_screen.dart';
import '../features/staff/presentation/screens/cart_screen.dart';
import '../features/staff/presentation/screens/catalog_screen.dart';
import '../features/staff/presentation/screens/order_detail_screen.dart';
import '../features/staff/presentation/screens/order_history_screen.dart';
import '../features/staff/presentation/screens/receipt_screen.dart';
import '../features/staff/presentation/screens/staff_home_screen.dart';

/// Gabungkan dua notifier supaya go_router menyegarkan redirect saat sesi
/// atau status onboarding berubah.
class _AuthFlowRefresh extends ChangeNotifier {
  _AuthFlowRefresh(this.auth, this.onboarding) {
    auth.addListener(_changed);
    onboarding.addListener(_changed);
  }

  final ChangeNotifier auth;
  final ChangeNotifier onboarding;

  void _changed() => notifyListeners();

  @override
  void dispose() {
    auth.removeListener(_changed);
    onboarding.removeListener(_changed);
    super.dispose();
  }
}

/// Tentukan halaman tujuan redirect berdasarkan sesi dan onboarding.
String? _redirect({
  required GoRouterState state,
  required AuthState auth,
  required bool restoring,
  required bool onboardingChecking,
  required bool onboardingSeen,
}) {
  final location = state.matchedLocation;

  // Selama storage masih dibaca, biarkan splash tampil supaya tidak kedip
  // lewat onboarding atau login sebelum status sebenarnya diketahui.
  if (restoring || onboardingChecking) return null;

  final isSplash = location == '/splash';
  final isOnboarding = location == '/onboarding';
  final isRole = location == '/role';
  final isLogin = location == '/login';
  final isRegister = location == '/register';
  final isPublic = isSplash || isOnboarding || isRole || isLogin || isRegister;
  final isOwnerRoute = location.startsWith('/owner');
  final isStaffRoute = location.startsWith('/staff');

  if (auth is AuthAuthenticated) {
    final isOwner = auth.user.role == 'owner';
    if (isPublic) return isOwner ? '/owner/home' : '/staff/home';
    if (isOwnerRoute && !isOwner) return '/staff/home';
    if (isStaffRoute && isOwner) return '/owner/home';
    return null;
  }

  // Belum masuk (AuthInitial / AuthError).
  if (isSplash) return onboardingSeen ? '/role' : '/onboarding';
  if (!onboardingSeen && !isOnboarding) return '/onboarding';
  if (onboardingSeen && isOnboarding) return '/role';
  // Daftar owner hanya tersedia setelah onboarding.
  if (isRegister && !onboardingSeen) return '/onboarding';
  // Rute protected menunggu pilih peran dan masuk.
  if (isOwnerRoute || isStaffRoute) {
    return onboardingSeen ? '/role' : '/onboarding';
  }
  return null;
}

/// Router utama dengan redirect berbasis state autentikasi dan onboarding.
final goRouterProvider = Provider<GoRouter>((ref) {
  final authNotifier = ref.read(authProvider.notifier);
  final onboardingNotifier = ref.read(onboardingProvider.notifier);

  return GoRouter(
    refreshListenable:
        _AuthFlowRefresh(authNotifier, onboardingNotifier),
    initialLocation: '/splash',
    redirect: (context, state) => _redirect(
      state: state,
      auth: authNotifier.currentState,
      restoring: authNotifier.restoring,
      onboardingChecking: onboardingNotifier.checking,
      onboardingSeen: onboardingNotifier.seen,
    ),
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/role',
        builder: (context, state) => const RoleSelectionScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),

      // ===== Owner =====
      GoRoute(
        path: '/owner/home',
        builder: (context, state) => const OwnerHomeScreen(),
      ),
      GoRoute(
        path: '/owner/products',
        builder: (context, state) => const ProductListScreen(),
      ),
      GoRoute(
        path: '/owner/products/new',
        builder: (context, state) => const ProductFormScreen(),
      ),
      GoRoute(
        path: '/owner/products/:id/edit',
        builder: (context, state) => ProductFormScreen(
          productId: int.tryParse(state.pathParameters['id'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/owner/products/:id',
        builder: (context, state) => ProductDetailScreen(
          productId: int.tryParse(state.pathParameters['id'] ?? '') ?? 0,
        ),
      ),
      GoRoute(
        path: '/owner/categories',
        builder: (context, state) => const CategoryListScreen(),
      ),
      GoRoute(
        path: '/owner/stock',
        builder: (context, state) => const StockScreen(),
      ),
      GoRoute(
        path: '/owner/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/owner/staff',
        builder: (context, state) => const StaffListScreen(),
      ),
      GoRoute(
        path: '/owner/plans',
        builder: (context, state) => const PlansScreen(),
      ),
      GoRoute(
        path: '/owner/orders/:id',
        redirect: (context, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
                ? '/owner/reports'
                : null,
        builder: (context, state) => OwnerOrderDetailScreen(
          orderId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/owner/more',
        builder: (context, state) => const MoreScreen(),
      ),

      // ===== Staff =====
      GoRoute(
        path: '/staff/home',
        builder: (context, state) => const StaffHomeScreen(),
      ),
      GoRoute(
        path: '/staff/catalog',
        builder: (context, state) => const CatalogScreen(),
      ),
      GoRoute(
        path: '/staff/cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/staff/receipt',
        // Struk butuh object order hasil checkout; tanpa extra (mis. refresh
        // halaman web) arahkan balik ke katalog daripada crash.
        redirect: (context, state) => state.extra is CreatedOrder ? null : '/staff/catalog',
        builder: (context, state) => ReceiptScreen(order: state.extra as CreatedOrder),
      ),
      GoRoute(
        path: '/staff/orders',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/staff/orders/:id',
        // Detail diambil dari API berdasarkan id, jadi refresh halaman tetap
        // aman (tidak butuh object order di `extra`).
        redirect: (context, state) =>
            int.tryParse(state.pathParameters['id'] ?? '') == null
                ? '/staff/orders'
                : null,
        builder: (context, state) => OrderDetailScreen(
          orderId: int.parse(state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/staff/account',
        builder: (context, state) => const AccountScreen(),
      ),
    ],
  );
});
