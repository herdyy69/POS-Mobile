import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/home/presentation/pages/home_page.dart';
import '../../features/home/presentation/pages/dashboard_page.dart';
import '../../features/transaction/presentation/pages/transactions_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/product/presentation/pages/product_list_page.dart';
import '../../features/product/presentation/pages/product_form_page.dart';
import '../../features/customer/presentation/pages/customer_list_page.dart';
import '../../features/customer/presentation/pages/customer_form_page.dart';
import '../../features/transaction/presentation/pages/create_order_page.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);

  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isAuthenticated = authState.value != null;
      final isSplash = state.matchedLocation == '/splash';
      final isLoggingIn = state.matchedLocation == '/login';

      if (isSplash) {
        return null;
      }

      if (!isAuthenticated && !isLoggingIn) {
        return '/login';
      }

      if (isAuthenticated && isLoggingIn) {
        return '/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (context, state) => const SplashPage()),
      GoRoute(path: '/login', builder: (context, state) => const LoginPage()),
      ShellRoute(
        builder: (context, state, child) => HomePage(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/transactions',
            builder: (context, state) => const TransactionsPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductListPage(),
      ),
      GoRoute(
        path: '/products/add',
        builder: (context, state) => const ProductFormPage(),
      ),
      GoRoute(
        path: '/products/edit/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return ProductFormPage(productId: id);
        },
      ),
      GoRoute(
        path: '/customers',
        builder: (context, state) => const CustomerListPage(),
      ),
      GoRoute(
        path: '/customers/add',
        builder: (context, state) => const CustomerFormPage(),
      ),
      GoRoute(
        path: '/customers/edit/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return CustomerFormPage(customerId: id);
        },
      ),
      GoRoute(
        path: '/orders/create',
        builder: (context, state) => const CreateOrderPage(),
      ),
    ],
  );
});
