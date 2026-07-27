import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/my_figuritas_service.dart';
import '../../services/user_service.dart';
import '../../services/trade_service.dart';
import '../../widgets/infinite_carousel_widget.dart';

class FigusScreen extends StatefulWidget {
  final int? userId;
  final String? username;

  const FigusScreen({
    super.key,
    this.userId,
    this.username,
  });

  @override
  State<FigusScreen> createState() => _FigusScreenState();
}

class _FigusScreenState extends State<FigusScreen> {
  int currentRealIndex = 0;

  final MyFiguritasService service = MyFiguritasService();

  bool loading = true;

  List<dynamic> figus = [];

  bool get isUserAlbum => widget.userId != null;

  @override
  void initState() {
    super.initState();
    loadFigus();
  }

//===========================================================
//  Load Figus
//===========================================================

  Future<void> loadFigus() async {
    try {
      final result = isUserAlbum
          ? await UserService.getUserFiguritas(widget.userId!)
          : await service.getMyFiguritas();

      if (!mounted) return;

      setState(() {
        figus = result;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loading = false;
      });
    }
  }

//===========================================================
//  Create Trade
//===========================================================
  Future<void> createTrade(int figuritaId) async {
    try {
      await TradeService.createTrade(
        targetId: widget.userId!,
        requestedFiguritaId: figuritaId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Solicitud de intercambio enviada"),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error creando trade: $e"),
        ),
      );
    }
  }

//===========================================================
//  Build Card
//===========================================================

  Widget buildCard(
    BuildContext context,
    int figuNumber,
    String figuName,
    double scale,
    double opacity,
    bool isCenter,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth * 0.42;
    final cardHeight = cardWidth * 1.55;

    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: cardWidth,
          height: cardHeight,
          decoration: BoxDecoration(
            color: Colors.blueGrey.shade100,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: isCenter ? 20 : 8,
                color: Colors.black26,
                offset: Offset(0, isCenter ? 10 : 4),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "#$figuNumber",
                style: TextStyle(
                  fontSize: isCenter ? 44 : 28,
                  fontWeight: FontWeight.bold,
                  color: isCenter ? Colors.black : Colors.black54,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                figuName,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: isCenter ? 18 : 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (figus.isEmpty) {
      return Center(
        child: Text(
          isUserAlbum
              ? "Este usuario no tiene figuritas"
              : "No tenés figuritas",
        ),
      );
    }

    final currentName = figus[currentRealIndex]["name"] ?? "";
    final currentRarity = figus[currentRealIndex]["rarity"] ?? "";
    final currentQuantity = figus[currentRealIndex]["quantity"] ?? 1;

    final currentFiguritaId = figus[currentRealIndex]["figurita_id"];

    return Column(
      children: [
        // =========================
        // HEADER
        // =========================
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(isUserAlbum ? Icons.person : Icons.collections),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isUserAlbum ? "Figus de ${widget.username}" : "Mis Figus",
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              if (isUserAlbum)
                IconButton(
                  onPressed: () {
                    context.go('/users');
                  },
                  icon: const Icon(Icons.arrow_back),
                ),
            ],
          ),
        ),

        // =========================
        // CARRUSEL
        // =========================
        Expanded(
          child: InfiniteCarouselWidget(
            key: ValueKey(figus.length),
            itemCount: figus.length,
            showSlider: true,
            showCounter: false,
            onChanged: (index) {
              setState(() {
                currentRealIndex = index;
              });
            },
            itemBuilder: (
              context,
              index,
              isCenter,
              scale,
              opacity,
            ) {
              final figuNumber = figus[index]["figurita_id"];
              final figuName = figus[index]["name"] ?? "";

              return buildCard(
                context,
                figuNumber,
                figuName,
                scale,
                opacity,
                isCenter,
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        Text(
          currentQuantity > 1
              ? "$currentName (x$currentQuantity)"
              : currentName,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          "Rareza: $currentRarity",
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          "${currentRealIndex + 1} / ${figus.length}",
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 12),

        // =========================
        // BOTÓN TRADE
        // =========================
        if (isUserAlbum)
          Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: ElevatedButton(
              onPressed: () {
                createTrade(currentFiguritaId);
              },
              child: const Text("Pedir figurita"),
            ),
          ),
      ],
    );
  }
}
