import 'package:flutter/material.dart';

import '../../services/home_service.dart';

class AlbumScreen extends StatefulWidget {
  const AlbumScreen({super.key});

  @override
  State<AlbumScreen> createState() => _AlbumScreenState();
}

class _AlbumScreenState extends State<AlbumScreen> {
  bool loading = true;

  List owned = [];
  List duplicates = [];
  List pasted = [];

  int progress = 0;

  @override
  void initState() {
    super.initState();
    loadAlbum();
  }

  Future<void> loadAlbum() async {
    try {
      final data = await HomeService.getAlbum();

      setState(() {
        owned = data["owned"] ?? [];
        duplicates = data["duplicates"] ?? [];
        pasted = data["pasted"] ?? [];
        progress = data["progress"] ?? 0;

        loading = false;
      });
    } catch (e) {
      debugPrint("ALBUM ERROR: $e");

      setState(() {
        loading = false;
      });
    }
  }

  Color getColor(String status) {
    switch (status) {
      case "owned":
        return Colors.blueAccent;
      case "duplicate":
        return Colors.orange;
      case "pasted":
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String getLabel(String status) {
    switch (status) {
      case "owned":
        return "OWNED";
      case "duplicate":
        return "X2";
      case "pasted":
        return "PEGADA";
      default:
        return "";
    }
  }

  Widget buildCard(dynamic item) {
    final status = item["status"] ?? "owned";

    return Container(
      decoration: BoxDecoration(
        color: getColor(status).withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: getColor(status)),
      ),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.image,
                  size: 30,
                ),
                const SizedBox(height: 6),
                Text(
                  item["name"] ?? "Figurita",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 6,
                vertical: 2,
              ),
              decoration: BoxDecoration(
                color: getColor(status),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                getLabel(status),
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return loading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Álbum $progress%",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: GridView.builder(
                    itemCount: owned.length + duplicates.length + pasted.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemBuilder: (context, index) {
                      if (index < owned.length) {
                        return buildCard({
                          ...owned[index],
                          "status": "owned",
                        });
                      }

                      if (index < owned.length + duplicates.length) {
                        return buildCard({
                          ...duplicates[index - owned.length],
                          "status": "duplicate",
                        });
                      }

                      return buildCard({
                        ...pasted[index - owned.length - duplicates.length],
                        "status": "pasted",
                      });
                    },
                  ),
                ),
              ],
            ),
          );
  }
}
