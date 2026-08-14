import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'app_routes.dart';

import '../../features/auth/login_screen.dart';
import '../../features/auth/reset_password_screen.dart';

import '../../features/home/home_dashboard_screen.dart';
import '../../features/store/store_screen.dart';
import '../../features/album/album_screen.dart';
import '../../features/figus/figus_screen.dart';
import '../../features/trades/trades_screen.dart';

import '../../features/trades/trade_offer_screen.dart';
import '../../features/users/users_screen.dart';

import '../../services/token_storage_service.dart';
import '../../features/packs/packs_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/profile/profile_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter router = GoRouter(
  initialLocation: AppRoutes.login,
  navigatorKey: _rootNavigatorKey,
  routes: [
    GoRoute(
      path: AppRoutes.login,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: AppRoutes.resetPassword,
      parentNavigatorKey: _rootNavigatorKey,
      builder: (context, state) {
        final token = state.uri.queryParameters['token'] ?? '';

        return ResetPasswordScreen(
          token: token,
        );
      },
    ),
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return HomeDashboardScreen(
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          builder: (context, state) => const HomeScreen(),
        ),
        // GoRoute(
        //   path: AppRoutes.home,
        //   redirect: (_, __) => AppRoutes.figus,
        // ),

        GoRoute(
          path: AppRoutes.figus,
          builder: (context, state) => const FigusScreen(),
        ),

        GoRoute(
          path: AppRoutes.album,
          builder: (context, state) => const AlbumScreen(),
        ),

        GoRoute(
          path: AppRoutes.packs,
          builder: (context, state) => const PacksScreen(),
        ),

        GoRoute(
          path: AppRoutes.store,
          builder: (context, state) => const StoreScreen(),
        ),

        GoRoute(
          path: AppRoutes.trades,
          builder: (context, state) => const TradesScreen(),
        ),

        GoRoute(
          path: AppRoutes.users,
          builder: (context, state) => const UsersScreen(),
        ),

        GoRoute(
          path: AppRoutes.profile,
          builder: (context, state) => const ProfileScreen(),
        ),

        // Ver figuritas normales de otro usuario
        GoRoute(
          path: AppRoutes.usersFigus,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;

            return FigusScreen(
              userId: data["userId"],
              username: data["username"],
            );
          },
        ),

        // Pantalla dentro de un intercambio
        GoRoute(
          path: "/trade-offer",
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;

            return TradeOfferScreen(
              tradeId: data["tradeId"],
              userId: data["userId"],
              username: data["username"],
              requestedFiguritaId: data["requestedFiguritaId"],
              requestedFiguritaName: data["requestedFiguritaName"],
            );
          },
        ),
      ],
    ),
  ],
  redirect: (context, state) {
    final location = state.uri.path;

    final token = TokenStorage.getAccessTokenSyncSafe();

    final loggedIn = token != null && token.isNotEmpty;

    final isLogin = location == AppRoutes.login;

    final isReset = location == AppRoutes.resetPassword;

    if (isReset) {
      return null;
    }

    if (!loggedIn && !isLogin) {
      return AppRoutes.login;
    }

    if (loggedIn && isLogin) {
      return AppRoutes.home;
    }

    return null;
  },
  errorBuilder: (context, state) {
    return Scaffold(
      body: Center(
        child: Text(
          'Ruta no encontrada: ${state.uri}',
        ),
      ),
    );
  },
);
