import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // agrego el logOut
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Lobby del Coleccionista",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.logout),
                tooltip: "Cerrar sesión",
                onPressed: () {
                  // Lo conectaremos en el siguiente paso.
                },
              ),
            ],
          ),
          // const Text(
          //   "Perfil del Coleccionista",
          //   style: TextStyle(
          //     fontSize: 28,
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
          // fin de agrego el logOut
          const SizedBox(
            height: 24,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 45,
                    child: Icon(
                      Icons.person,
                      size: 50,
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  const Text(
                    "Nombre del usuario",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(
                    height: 6,
                  ),
                  const Text(
                    "@nickname",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    "Estadísticas",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(
                    height: 12,
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.style,
                    ),
                    title: Text(
                      "Figuritas coleccionadas",
                    ),
                    subtitle: Text(
                      "110 / 340",
                    ),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.inventory_2,
                    ),
                    title: Text(
                      "Packs abiertos",
                    ),
                    subtitle: Text(
                      "25",
                    ),
                  ),
                  ListTile(
                    leading: Icon(
                      Icons.swap_horiz,
                    ),
                    title: Text(
                      "Trades realizados",
                    ),
                    subtitle: Text(
                      "12",
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(
                    Icons.settings,
                  ),
                  title: Text(
                    "Configuración",
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                  ),
                ),
                ListTile(
                  leading: Icon(
                    Icons.language,
                  ),
                  title: Text(
                    "Idioma",
                  ),
                  subtitle: Text(
                    "Español",
                  ),
                  trailing: Icon(
                    Icons.chevron_right,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
