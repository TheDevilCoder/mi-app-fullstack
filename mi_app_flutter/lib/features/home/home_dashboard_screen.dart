import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/routing/app_routes.dart';
import '../../services/home_service.dart';

//class HomeDashboardScreen extends StatelessWidget {
class HomeDashboardScreen extends StatefulWidget {
  final Widget child;

  const HomeDashboardScreen({
    super.key,
    required this.child,
  });

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  int unreadTrades = 0;

  @override
  void initState() {
    super.initState();
    _loadUnreadTrades();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final location = GoRouterState.of(context).uri.path;

    if (location == AppRoutes.home) {
      _loadUnreadTrades();
    }
  }

  Future<void> _loadUnreadTrades() async {
    try {
      final data = await HomeService.getDashboard();

      if (!mounted) return;

      setState(() {
        unreadTrades = data["notifications"]["unread_trades"] ?? 0;
      });
    } catch (_) {}
  }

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
              horizontal: 12,
              vertical: 6,
            ),
            width: double.infinity,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    context.go(
                      AppRoutes.home,
                    );
                  },
                  child: const _HubButton(),
                ),
                const SizedBox(
                  width: 10,
                ),
                const Expanded(
                  child: Text(
                    "Coleccionista",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    context.go(
                      AppRoutes.profile,
                    );
                  },
                  child: const _ProfileButton(),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: widget.child,
          ),
          const Divider(),
          BottomNavigationBar(
            currentIndex: currentIndex,
            onTap: (index) {
              context.go(
                _route(index),
              );
            },
            type: BottomNavigationBarType.fixed,
            // items: const [
            items: [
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
              // Icono footer Trade
              BottomNavigationBarItem(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.swap_horiz),
                    if (unreadTrades > 0)
                      Positioned(
                        right: -8,
                        top: -8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "$unreadTrades",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                label: "Trades",
              ),
              // BottomNavigationBarItem(
              //   icon: Icon(Icons.swap_horiz),
              //   label: "Trades",
              // ),
              // Fin icono footer trade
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

class _HubButton extends StatelessWidget {
  const _HubButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          width: 1.5,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.home,
            size: 20,
          ),
          SizedBox(
            height: 2,
          ),
          Text(
            "HUB",
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          width: 1.5,
        ),
      ),
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            size: 20,
          ),
          SizedBox(
            height: 2,
          ),
          Text(
            "PERFIL",
            style: TextStyle(
              fontSize: 7,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
