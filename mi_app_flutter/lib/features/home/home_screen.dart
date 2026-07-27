import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../layout/main_layout.dart';
import '../../services/home_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool loading = true;

  int packCount = 0;
  int albumProgress = 0;
  int totalFiguritas = 0;
  int pastedFiguritas = 0;

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {
    try {
      final packs = await HomeService.getMyPacks();
      final album = await HomeService.getAlbum();

      final owned = album["owned"] ?? [];
      final pasted = album["pasted"] ?? [];
      final progress = album["progress"] ?? 0;

      setState(() {
        //packCount = packs["count"] ?? 0;
        packCount = packs.length;

        pastedFiguritas = pasted.length;
        totalFiguritas = owned.length + pasted.length;

        albumProgress = progress;

        loading = false;
      });
    } catch (e) {
      debugPrint("HOME ERROR: $e");

      setState(() {
        loading = false;
      });
    }
  }

  Widget buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 120,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icon, size: 48),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(subtitle),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      selectedIndex: 0,
      onItemTapped: (index) {
        switch (index) {
          case 0:
            context.go('/home');
            break;
          case 1:
            context.go('/album');
            break;
          case 2:
            context.go('/store');
            break;
          case 3:
            context.go('/profile');
            break;
        }
      },
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Lobby del Coleccionista",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "📦 $packCount packs sin abrir   •   🃏 $pastedFiguritas pegadas",
                  ),
                  const SizedBox(height: 24),
                  buildMenuCard(
                    icon: Icons.menu_book,
                    title: "Álbum",
                    subtitle: "$albumProgress% completado",
                    onTap: () => context.go('/album'),
                  ),
                  buildMenuCard(
                    icon: Icons.inventory_2,
                    title: "Packs",
                    subtitle: "$packCount packs pendientes de apertura",
                    onTap: () => context.go('/packs'),
                  ),
                  buildMenuCard(
                    icon: Icons.style,
                    title: "Mis Figus",
                    subtitle: "$totalFiguritas figuritas en colección",
                    onTap: () => context.go('/figus'),
                  ),
                  buildMenuCard(
                    icon: Icons.handshake,
                    title: "Intercambios",
                    subtitle: "Buscar usuarios para intercambiar",
                    onTap: () => context.go('/trades'),
                  ),
                  buildMenuCard(
                    icon: Icons.shopping_cart,
                    title: "Tienda",
                    subtitle: "Comprar nuevos packs",
                    onTap: () => context.go('/store'),
                  ),
                ],
              ),
            ),
    );
  }
}
