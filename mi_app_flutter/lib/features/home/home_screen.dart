import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../services/home_service.dart';

import '../../widgets/infinite_carousel_widget.dart';
import '../../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int activeIndex = 0;

  Map<String, dynamic>? dashboard;

  bool loadingDashboard = true;

  final List<_HomeOption> options = const [
    _HomeOption(
      icon: Icons.style,
      title: "Mis Figus",
      route: "/figus",
    ),
    _HomeOption(
      icon: Icons.menu_book,
      title: "Álbum",
      route: "/album",
    ),
    _HomeOption(
      icon: Icons.inventory_2,
      title: "Packs",
      route: "/packs",
    ),
    _HomeOption(
      icon: Icons.store,
      title: "Tienda",
      route: "/store",
    ),
    _HomeOption(
      icon: Icons.swap_horiz,
      title: "Trades",
      route: "/trades",
    ),
    _HomeOption(
      icon: Icons.people,
      title: "Usuarios",
      route: "/users",
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    try {
      final data = await HomeService.getDashboard();

      if (!mounted) return;

      setState(() {
        debugPrint("DASHBOARD NOTIFICATIONS: ${data["notifications"]}");
        dashboard = data;
        loadingDashboard = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loadingDashboard = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // hasta acá la modificación de agregar el logout
          // const Text(
          //   "Lobby del Coleccionista",
          //   style: TextStyle(
          //     fontSize: 28,
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Lobby del Coleccionista",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: "Cerrar sesión",
                onPressed: () async {
                  await AuthService.logout();

                  if (!mounted) return;

                  context.go("/login");
                },
              ),
            ],
          ),
// hasta acá la modificación de agregar el logout
          const SizedBox(
            height: 12,
          ),
          const Text(
            "Tu centro de colección",
            style: TextStyle(
              fontSize: 16,
            ),
          ),
          const SizedBox(
            height: 24,
          ),
          SizedBox(
            height: 240,
            child: InfiniteCarouselWidget(
              itemCount: options.length,
              onChanged: (index) {
                setState(() {
                  activeIndex = index;
                });
              },
              itemBuilder: (
                context,
                index,
                isCenter,
                scale,
                opacity,
              ) {
                final option = options[index];

                return Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: GestureDetector(
                      // SOLO EL ITEM CENTRAL TIENE ACCION
                      onTap: isCenter
                          ? () {
                              context.go(
                                option.route,
                              );
                            }
                          : null,

                      child: Card(
                        elevation: isCenter ? 8 : 2,
                        child: SizedBox(
                          width: 180,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Icon(
                                    option.icon,
                                    size: isCenter ? 72 : 64,
                                  ),
                                  if (option.route == "/trades" &&
                                      dashboard != null &&
                                      (dashboard!["notifications"]
                                                  ["unread_trades"] ??
                                              0) >
                                          0)
                                    Positioned(
                                      right: -14,
                                      top: -10,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 7,
                                          vertical: 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          "${dashboard!["notifications"]["unread_trades"]}",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              ////Icono anterior
                              // Icon(
                              //   option.icon,
                              //   size: isCenter ? 72 : 64,
                              // ),
                              ////Fin Icono anterior
                              const SizedBox(
                                height: 16,
                              ),
                              Text(
                                option.title,
                                style: TextStyle(
                                  fontSize: isCenter ? 22 : 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (isCenter)
                                const Padding(
                                  padding: EdgeInsets.only(
                                    top: 8,
                                  ),
                                  child: Text(
                                    "Abrir",
                                    style: TextStyle(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(
            height: 24,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Resumen",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Text(
                    "Módulo activo: ${options[activeIndex].title}",
                  ),
                  // desde acá el agregado
                  const SizedBox(
                    height: 12,
                  ),

                  if (loadingDashboard)
                    const Center(
                      child: CircularProgressIndicator(),
                    )
                  else if (dashboard != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "👤 ${dashboard!["user"]["display_name"]}",
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "📖 Álbum: ${dashboard!["album"]["pasted"]}/${dashboard!["album"]["total"]} (${dashboard!["album"]["progress"]}%)",
                        ),
                        Text(
                          "📦 Packs sin abrir: ${dashboard!["packs"]["unopened"]}",
                        ),
                        Text(
                          "🃏 Duplicadas: ${dashboard!["inventory"]["duplicates"]}",
                        ),
                        Text(
                          "🤝 Trades recibidos: ${dashboard!["trades"]["received_pending"]}",
                        ),
                        Text(
                          "📤 Trades enviados: ${dashboard!["trades"]["sent_pending"]}",
                        ),
                        Text(
                          "✅ Trades completados: ${dashboard!["trades"]["completed"]}",
                        ),
                        const SizedBox(height: 16),
                        const Divider(),
                        const Text(
                          "Notificaciones",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (dashboard!["notifications"]["packs"] == true)
                          const Text("🔔 Tenés packs para abrir"),
                        if (dashboard!["notifications"]["trades"] == true)
                          const Text(
                              "🔔 Tenés solicitudes de trade pendientes"),
                        if (dashboard!["notifications"]["packs"] == false &&
                            dashboard!["notifications"]["trades"] == false)
                          const Text("✅ No tenés notificaciones"),
                      ],
                    )
                  else
                    const Text(
                      "No se pudo cargar el dashboard.",
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeOption {
  final IconData icon;

  final String title;

  final String route;

  const _HomeOption({
    required this.icon,
    required this.title,
    required this.route,
  });
}
