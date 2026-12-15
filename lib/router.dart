
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'models/order_model.dart';
import 'models/user_model.dart';
import 'services/firebase_service.dart';
import 'widgets/app_shell.dart';
import 'widgets/web_shell.dart';
import 'screens/vendor/vendor_add_product_screen.dart';
import 'screens/vendor/vendor_order_tracking_screen.dart';

import 'screens/auth/splash_screen.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/signup_screen.dart';
import 'screens/auth/forgot_password_screen.dart';

import 'screens/customer/home_screen.dart';
import 'screens/customer/categories_screen.dart';
import 'screens/customer/equipment_listing_screen.dart';
import 'screens/customer/equipment_detail_screen.dart';
import 'screens/customer/availability_calendar_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/checkout_screen.dart' hide OrderTrackingScreen;
import 'screens/customer/payment_screen.dart';
import 'screens/customer/order_confirmation_screen.dart';
import 'screens/customer/order_tracking_screen.dart';
import 'screens/customer/booking_history_screen.dart';
import 'screens/customer/vendor_items_screen.dart';

import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_users_screen.dart';
import 'screens/admin/admin_vendor_approval_screen.dart';
import 'screens/admin/admin_reports_screen.dart';

import 'screens/features/notifications_screen.dart';
import 'screens/features/chat_list_screen.dart';
import 'screens/features/chat_detail_screen.dart';
import 'screens/features/chat_screen.dart';
import 'screens/features/support_screen.dart';
import 'screens/features/profile_screen.dart';
import 'screens/features/ai_recommendations_screen.dart';

// ── Web screen imports ────────────────────────────────────────────────────────
import 'screens/web/web_home_screen.dart';
import 'screens/web/web_categories_screen.dart';
import 'screens/web/web_login_screen.dart';
import 'screens/web/web_signup_screen.dart';
import 'screens/web/web_equipment_detail_screen.dart';
import 'screens/web/web_profile_screen.dart';
import 'screens/web/web_vendors_screen.dart';
import 'screens/web/web_vendor_dashboard_screen.dart';

/// Public routes that don't require authentication.
const _publicRoutes = [
  '/splash',
  '/onboarding-1',
  '/onboarding-2',
  '/onboarding-3',
  '/login',
  '/signup',
  '/forgot-password',
];

/// Determines whether to use the web layout.
/// Uses [kIsWeb] so this is evaluated at runtime.
bool get _isWeb => kIsWeb;

/// Notifies [GoRouter] when Firebase Auth state changes (sign-in, sign-out,
/// or async session restoration on web).
class _AuthRefreshNotifier extends ChangeNotifier {
  StreamSubscription<User?>? _sub;

  _AuthRefreshNotifier() {
    if (Firebase.apps.isNotEmpty) {
      _sub = FirebaseAuth.instance.authStateChanges().listen(
        (_) => notifyListeners(),
        onError: (_) {},
      );
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final GoRouter appRouter = GoRouter(
  initialLocation: _isWeb ? '/home' : '/splash',
  refreshListenable: _AuthRefreshNotifier(),
  redirect: (context, state) {
    final loggedIn =
        Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;
    final path = state.uri.path;
    final isPublic = _publicRoutes.any((r) => path.startsWith(r));

    if (path == '/' || path == '/index.html') {
      return loggedIn ? '/home' : (_isWeb ? '/login' : '/splash');
    }

    // Unauthenticated user trying to reach a protected route → send to login.
    if (!loggedIn && !isPublic) return '/login';

    // Authenticated user trying to reach login or signup → send home.
    if (loggedIn && (path == '/login' || path == '/signup')) return '/home';

    return null; // no redirect needed
  },
  errorBuilder: (context, state) => Scaffold(
    backgroundColor: const Color(0xFF0F172A),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.explore_off_rounded,
                color: Color(0xFF06B6D4), size: 52),
            const SizedBox(height: 16),
            const Text(
              'Page not found',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Return to GearNest'),
            ),
          ],
        ),
      ),
    ),
  ),
  routes: [
    GoRoute(
      path: '/',
      redirect: (_, __) => _isWeb ? '/home' : '/splash',
    ),
    GoRoute(
      path: '/index.html',
      redirect: (_, __) => _isWeb ? '/home' : '/splash',
    ),
    // ── Auth / Onboarding (no shell) ──────────────────────────────────────────
    // On web: skip splash/onboarding — use split-panel auth directly.
    if (!_isWeb) ...[
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding-1', builder: (_, __) => const OnboardingScreen(page: 1)),
      GoRoute(path: '/onboarding-2', builder: (_, __) => const OnboardingScreen(page: 2)),
      GoRoute(path: '/onboarding-3', builder: (_, __) => const OnboardingScreen(page: 3)),
    ] else ...[
      GoRoute(path: '/splash', redirect: (_, __) => '/home'),
      GoRoute(path: '/onboarding-1', redirect: (_, __) => '/home'),
      GoRoute(path: '/onboarding-2', redirect: (_, __) => '/home'),
      GoRoute(path: '/onboarding-3', redirect: (_, __) => '/home'),
    ],

    // Auth routes — platform-adaptive
    GoRoute(
      path: '/login',
      builder: (_, __) =>
          _isWeb ? const WebLoginScreen() : const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (_, __) =>
          _isWeb ? const WebSignupScreen() : const SignUpScreen(),
    ),
    GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),

    // ── Main shell — platform-adaptive shell wrapper ──────────────────────────
    ShellRoute(
      builder: (context, state, child) =>
          _isWeb ? WebShell(child: child) : AppShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: (_, __) => _isWeb
              ? StreamBuilder<UserModel?>(
                  stream: FirebaseService().userProfileStream(),
                  builder: (context, snapshot) {
                    if (snapshot.data?.role == 'Vendor') {
                      return const WebVendorDashboardScreen();
                    }
                    return const WebHomeScreen();
                  },
                )
              : const HomeScreen(),
        ),
        GoRoute(
          path: '/categories',
          builder: (_, __) =>
              _isWeb ? const WebCategoriesScreen() : const CategoriesScreen(),
        ),
        GoRoute(
          path: '/vendors',
          builder: (_, __) =>
              _isWeb ? const WebVendorsScreen() : const CategoriesScreen(),
        ),
        GoRoute(
          path: '/vendor-dashboard',
          builder: (_, __) => const WebVendorDashboardScreen(),
        ),
        GoRoute(path: '/add-product', builder: (_, __) => const VendorAddProductScreen()),
        GoRoute(path: '/vendor-orders', builder: (_, __) => const VendorOrderTrackingScreen()),
        GoRoute(
          path: '/order-tracking',
          builder: (_, state) => OrderTrackingScreen(orderId: state.extra as String?),
        ),
        GoRoute(path: '/chat', builder: (_, __) => const ChatListScreen()),
        GoRoute(
          path: '/profile',
          builder: (_, __) =>
              _isWeb ? const WebProfileScreen() : const ProfileScreen(),
        ),
      ],
    ),

    // ── Customer sub-screens ──────────────────────────────────────────────────
    GoRoute(path: '/equipment-listing', builder: (_, __) => const EquipmentListingScreen()),
    GoRoute(
      path: '/vendor-items/:id',
      builder: (_, state) => VendorItemsScreen(vendorId: state.pathParameters['id'] ?? ''),
    ),
    GoRoute(
      path: '/equipment-detail/:id',
      builder: (_, state) {
        final id = state.pathParameters['id'] ?? '1';
        return _isWeb
            ? WebEquipmentDetailScreen(id: id)
            : EquipmentDetailScreen(id: id);
      },
    ),
    GoRoute(path: '/availability-calendar', builder: (_, __) => const AvailabilityCalendarScreen()),
    GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
    GoRoute(path: '/checkout', builder: (_, __) => const CheckoutScreen()),
    GoRoute(
      path: '/payment',
      builder: (_, state) => PaymentScreen(order: state.extra as OrderModel?),
    ),
    GoRoute(path: '/order-confirmation', builder: (_, __) => const OrderConfirmationScreen()),
    GoRoute(path: '/booking-history', builder: (_, __) => const BookingHistoryScreen()),

    // ── Admin (no shell) ──────────────────────────────────────────────────────
    GoRoute(path: '/admin-dashboard', builder: (_, __) => const AdminDashboardScreen()),
    GoRoute(path: '/admin-users', builder: (_, __) => const AdminUsersScreen()),
    GoRoute(path: '/admin-vendor-approval', builder: (_, __) => const AdminVendorApprovalScreen()),
    GoRoute(path: '/admin-reports', builder: (_, __) => const AdminReportsScreen()),

    // ── Feature screens ───────────────────────────────────────────────────────
    GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
    GoRoute(path: '/support', builder: (_, __) => const SupportScreen()),
    GoRoute(path: '/ai-recommendations', builder: (_, __) => const AiRecommendationsScreen()),
    GoRoute(
      path: '/chat-detail',
      builder: (_, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return ChatDetailScreen(
          partnerId: extra['partnerId'] as String? ?? '',
          partnerName: extra['partnerName'] as String? ?? 'User',
        );
      },
    ),
  ],
);
