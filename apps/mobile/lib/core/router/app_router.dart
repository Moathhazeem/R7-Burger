import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/splash_onboarding_screen.dart';
import '../../features/auth/presentation/terms_screen.dart';
import '../../features/menu/presentation/home_screen.dart';
import '../../features/menu/presentation/meal_builder_sheet.dart';
import '../../features/menu/models/menu_models.dart';
import '../../features/menu/presentation/menu_categories_screen.dart';
import '../../features/menu/presentation/product_search_screen.dart';
import '../../features/ai_chat/presentation/ai_chat_sheet.dart';
import '../../features/cart/presentation/cart_sheet.dart';
import '../../features/orders/presentation/checkout_screen.dart';
import '../../features/orders/presentation/orders_screen.dart';
import '../../features/retention/presentation/coupons_screen.dart';
import '../../features/retention/presentation/favorites_screen.dart';
import '../../features/retention/presentation/notifications_screen.dart';
import '../../features/retention/presentation/profile_screen.dart';
import '../../features/tracking/presentation/tracking_screen.dart';
import '../widgets/r7_mobile_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/onboarding',
    routes: [
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const SplashOnboardingScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (context, state) => const TermsScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => R7MobileShell(
          location: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeScreen(),
            ),
          ),
          GoRoute(
            path: '/orders',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: OrdersScreen(),
            ),
          ),
          GoRoute(
            path: '/categories',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MenuCategoriesScreen(),
            ),
          ),
          GoRoute(
            path: '/favorites',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FavoritesScreen(),
            ),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfileScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/search',
        builder: (context, state) => const ProductSearchScreen(),
      ),
      GoRoute(
        path: '/assistant',
        builder: (context, state) => const AiChatSheet(),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) => ProductRouteScreen(
          key: ValueKey(state.pathParameters['id']),
          productId: state.pathParameters['id'] ?? '',
          initialItem: state.extra is MenuItem ? state.extra as MenuItem : null,
        ),
      ),
      GoRoute(
        path: '/cart',
        builder: (context, state) => const CartSheet(),
      ),
      GoRoute(
        path: '/checkout',
        builder: (context, state) => const CheckoutScreen(),
      ),
      GoRoute(
        path: '/tracking/:orderId',
        builder: (context, state) => TrackingScreen(
          orderId: state.pathParameters['orderId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/coupons',
        builder: (context, state) => const CouponsScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
  );
});
