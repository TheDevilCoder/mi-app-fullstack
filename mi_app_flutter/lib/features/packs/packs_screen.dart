import 'package:flutter/material.dart';

import '../../services/home_service.dart';
import '../../widgets/empty_state_widget.dart';
import '../../l10n/app_messages.dart';

class PacksScreen extends StatefulWidget {
  const PacksScreen({super.key});

  @override
  State<PacksScreen> createState() => _PacksScreenState();
}

class _PacksScreenState extends State<PacksScreen> {
  bool loading = true;
  bool openingPack = false;

  List<dynamic> packs = [];

  @override
  void initState() {
    super.initState();
    loadPacks();
  }

  Future<void> loadPacks() async {
    try {
      final data = await HomeService.getMyPacks();

      if (!mounted) return;

      setState(() {
        packs = data;
        loading = false;
      });
    } catch (e) {
      debugPrint("PACKS ERROR: $e");

      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> openPack(
    int userPackId,
  ) async {
    if (openingPack) return;

    try {
      setState(() {
        openingPack = true;
      });

      final result = await HomeService.openPack(
        userPackId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result["message"] ?? "Pack abierto",
          ),
        ),
      );

      await loadPacks();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $e",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          openingPack = false;
        });
      }
    }
  }

  Widget buildPackCard(
    Map<String, dynamic> pack,
  ) {
    final userPackId = pack["id"];

    return Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.inventory_2,
            size: 72,
          ),
          const SizedBox(height: 12),
          Text(
            "Pack #$userPackId",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: openingPack
                ? null
                : () => openPack(
                      userPackId,
                    ),
            child: const Text(
              "Abrir",
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    // if (packs.isEmpty) {
    //   return const Center(
    //     child: Text(
    //       "No tenés packs pendientes",
    //       style: TextStyle(
    //         fontSize: 18,
    //       ),
    //     ),
    //   );
    // }

    if (packs.isEmpty) {
      return EmptyStateWidget(
        message: AppMessages.get(
          "noPacks",
        ),
        icon: Icons.inventory_2,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: packs.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
      ),
      itemBuilder: (context, index) {
        return buildPackCard(
          packs[index] as Map<String, dynamic>,
        );
      },
    );
  }
}
