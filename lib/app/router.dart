import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/presentation/login_page.dart';
import '../features/auth/presentation/onboarding_page.dart';
import '../features/auth/presentation/splash_page.dart';
import '../features/cart/presentation/cart_page.dart';
import '../features/checkout/presentation/checkout_page.dart';
import '../features/checkout/presentation/paying_page.dart';
import '../features/checkout/presentation/payment_done_page.dart';
import '../features/coupons/presentation/coupons_page.dart';
import '../features/detail/presentation/burger_detail_page.dart';
import '../features/favorites/presentation/favorites_page.dart';
import '../features/home/presentation/home_page.dart';
import '../features/orders/presentation/order_detail_page.dart';
import '../features/orders/presentation/orders_page.dart';
import '../features/profile/presentation/addresses_page.dart';
import '../features/profile/presentation/payment_methods_page.dart';
import '../features/profile/presentation/profile_page.dart';
import '../features/tracking/presentation/track_page.dart';

final GlobalKey<NavigatorState> candelaRootNavKey =
    GlobalKey<NavigatorState>(debugLabel: 'candela-root');

Page<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 260),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(opacity: animation, child: child);
    },
  );
}

GoRouter buildCandelaRouter({
  String initialLocation = '/splash',
  bool splashAutoNavigate = true,
}) {
  return GoRouter(
    navigatorKey: candelaRootNavKey,
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (c, s) => _fadePage(
          s,
          SplashPage(autoNavigate: splashAutoNavigate),
        ),
      ),
      GoRoute(
        path: '/onboarding',
        pageBuilder: (c, s) => _fadePage(s, const OnboardingPage()),
      ),
      GoRoute(
        path: '/login',
        pageBuilder: (c, s) => _fadePage(s, const LoginPage()),
      ),
      GoRoute(
        path: '/home',
        pageBuilder: (c, s) => _fadePage(s, const HomePage()),
      ),
      GoRoute(
        path: '/det/:id',
        pageBuilder: (c, s) => _fadePage(
          s,
          BurgerDetailPage(productId: s.pathParameters['id'] ?? 'clasica'),
        ),
      ),
      GoRoute(
        path: '/cart',
        pageBuilder: (c, s) => _fadePage(s, const CartPage()),
      ),
      GoRoute(
        path: '/checkout',
        pageBuilder: (c, s) => _fadePage(s, const CheckoutPage()),
      ),
      GoRoute(
        path: '/paying',
        pageBuilder: (c, s) => _fadePage(s, const PayingPage()),
      ),
      GoRoute(
        path: '/done',
        pageBuilder: (c, s) => _fadePage(s, const PaymentDonePage()),
      ),
      GoRoute(
        path: '/track',
        pageBuilder: (c, s) => _fadePage(s, const TrackPage()),
      ),
      GoRoute(
        path: '/orders',
        pageBuilder: (c, s) => _fadePage(s, const OrdersPage()),
      ),
      GoRoute(
        path: '/order/:code',
        pageBuilder: (c, s) => _fadePage(
          s,
          OrderDetailPage(orderCode: s.pathParameters['code'] ?? 'CD-1038'),
        ),
      ),
      GoRoute(
        path: '/favs',
        pageBuilder: (c, s) => _fadePage(s, const FavoritesPage()),
      ),
      GoRoute(
        path: '/cupones',
        pageBuilder: (c, s) => _fadePage(s, const CouponsPage()),
      ),
      GoRoute(
        path: '/profile',
        pageBuilder: (c, s) => _fadePage(s, const ProfilePage()),
      ),
      GoRoute(
        path: '/addrs',
        pageBuilder: (c, s) => _fadePage(s, const AddressesPage()),
      ),
      GoRoute(
        path: '/pays',
        pageBuilder: (c, s) => _fadePage(s, const PaymentMethodsPage()),
      ),
    ],
  );
}
