import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/auth/screens/verify_email_screen.dart';
import '../../features/auth/screens/forgot_password_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/categories/categories_screen.dart';
import '../../features/products/product_detail_screen.dart';
import '../../features/wishlist/wishlist_screen.dart';
import '../../features/cart/cart_screen.dart';
import '../../features/search/search_screen.dart';
import '../../features/profile/profile_screen.dart';
import '../../features/checkout/address_list_screen.dart';
import '../../features/admin/admin_dashboard_screen.dart';
import '../../features/checkout/checkout_screen.dart';
import '../../features/checkout/address_form_screen.dart';
import '../../features/checkout/order_success_screen.dart';
import '../../features/orders/order_history_screen.dart';
import '../../features/orders/order_details_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/portal/portal_screen.dart';
import '../../features/chat/chat_home_screen.dart';
import '../../features/chat/chat_room_screen.dart';

/// GoRouter configuration with auth + admin guards.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoggedIn = AuthService.isSignedIn;
      final loc = state.matchedLocation;

      // Allow splash screen to show initially
      if (loc == '/splash') return null;

      final isAuthRoute = loc == '/login' ||
          loc == '/signup' ||
          loc == '/verify-email' ||
          loc == '/forgot-password';

      // If not logged in and trying to access protected route → login
      if (!isLoggedIn && !isAuthRoute) {
        return '/login';
      }

      // If logged in and on auth route → portal gateway
      if (isLoggedIn && isAuthRoute) {
        return '/portal';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/portal',
        name: 'portal',
        builder: (context, state) => const PortalScreen(),
      ),
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) => const ChatHomeScreen(),
      ),
      GoRoute(
        path: '/chat/room/:id',
        name: 'chat-room',
        builder: (context, state) {
          final otherId = state.pathParameters['id']!;
          final extra = state.extra as Map<String, dynamic>? ?? {};
          final name = extra['name']?.toString() ?? 'Chat';
          return ChatRoomScreen(
            otherUserId: otherId,
            otherUserName: name,
          );
        },
      ),
      // ── Auth Routes ──────────────────────────────────
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        builder: (context, state) => const SignupScreen(),
      ),
      GoRoute(
        path: '/verify-email',
        name: 'verify-email',
        builder: (context, state) {
          final email = state.extra as String? ?? '';
          return VerifyEmailScreen(email: email);
        },
      ),
      GoRoute(
        path: '/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),

      // ── Main App Routes ──────────────────────────────
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/categories',
        name: 'categories',
        builder: (context, state) => const CategoriesScreen(),
      ),
      GoRoute(
        path: '/categories/:id',
        name: 'category-products',
        builder: (context, state) => CategoryProductsScreen(
          categoryId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/product/:id',
        name: 'product-detail',
        builder: (context, state) => ProductDetailScreen(
          productId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/search',
        name: 'search',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/wishlist',
        name: 'wishlist',
        builder: (context, state) => const WishlistScreen(),
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        builder: (context, state) => const CartScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),

      // ── Checkout & Orders Routes (Phase 3) ───────────────
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/address/new',
        name: 'new-address',
        builder: (context, state) => const AddressFormScreen(),
      ),
      GoRoute(
        path: '/order-success/:id',
        name: 'order-success',
        builder: (context, state) => OrderSuccessScreen(
          orderId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        builder: (context, state) => const OrderHistoryScreen(),
      ),
      GoRoute(
        path: '/orders/:id',
        name: 'order-details',
        builder: (context, state) => OrderDetailsScreen(
          orderId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '/addresses',
        name: 'addresses',
        builder: (context, state) => const AddressListScreen(),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin',
        builder: (context, state) => const AdminDashboardScreen(),
      ),
    ],
  );
});
