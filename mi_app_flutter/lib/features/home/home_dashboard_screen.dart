import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../services/token_storage_service.dart';

class HomeDashboardScreen extends StatelessWidget {
  final Widget child;

  const HomeDashboardScreen({
    super.key,
    required this.child,
  });

  int _getIndex(String path) {
    switch (path) {
      case AppRoutes.figus:
        return 0;

      case AppRoutes.album:
        return 1;

      case AppRoutes.packs:
        return 2;

      case AppRoutes.store:
        return 3;

      case AppRoutes.trades:
        return 4;

      case AppRoutes.users:
        return 5;

      default:
        return 0;
    }
  }

  String _route(int index) {
    switch (index) {
      case 0:
        return AppRoutes.figus;

      case 1:
        return AppRoutes.album;

      case 2:
        return AppRoutes.packs;

      case 3:
        return AppRoutes.store;

      case 4:
        return AppRoutes.trades;

      case 5:
        return AppRoutes.users;

      default:
        return AppRoutes.figus;
    }
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final currentIndex = _getIndex(location);

    return Scaffold(
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            width: double.infinity,
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    "⚙️ HUB",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: "Cerrar sesión",
                  icon: const Icon(Icons.logout),
                  onPressed: () async {
                    await TokenStorage.clear();

                    if (context.mounted) {
                      context.go(AppRoutes.login);
                    }
                  },
                ),
              ],
            ),
          ),
          // Container(
          //   padding: const EdgeInsets.all(16),
          //   width: double.infinity,
          //   child: const Text(
          //     "⚙️ HUB",
          //     style: TextStyle(
          //       fontSize: 20,
          //       fontWeight: FontWeight.bold,
          //     ),
          //   ),
          // ),
          const Divider(),
          Expanded(
            child: child,
          ),
          const Divider(),
          BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) {
              context.go(_route(index));
            },
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.style),
                label: "Figus",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.menu_book),
                label: "Álbum",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2),
                label: "Packs",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.store),
                label: "Tienda",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.swap_horiz),
                label: "Trades",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.people),
                label: "Users",
              ),
            ],
          ),
        ],
      ),
    );
  }
}
