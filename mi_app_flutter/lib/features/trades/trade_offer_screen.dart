import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../services/user_service.dart';
import '../../services/trade_service.dart';
import '../../widgets/infinite_carousel_widget.dart';

class TradeOfferScreen extends StatefulWidget {
  final int tradeId;
  final int userId;
  final String username;

  final int requestedFiguritaId;
  final String requestedFiguritaName;

  const TradeOfferScreen({
    super.key,
    required this.tradeId,
    required this.userId,
    required this.username,
    required this.requestedFiguritaId,
    required this.requestedFiguritaName,
  });

  @override
  State<TradeOfferScreen> createState() => _TradeOfferScreenState();
}

class _TradeOfferScreenState extends State<TradeOfferScreen> {
  bool loading = true;

  List<dynamic> figus = [];

  int currentIndex = 0;

  @override
  void initState() {
    super.initState();

    loadFigus();
  }

  Future<void> loadFigus() async {
    try {
      final result = await UserService.getUserFiguritas(
        widget.userId,
      );

      if (!mounted) return;

      setState(() {
        figus = result;

        loading = false;
      });
    } catch (e) {
      debugPrint(
        "ERROR LOAD TRADE FIGUS: $e",
      );

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> sendOffer() async {
    final figuritaId = figus[currentIndex]["figurita_id"];

    try {
      await TradeService.counterOffer(
        tradeId: widget.tradeId,
        figuritaId: figuritaId,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Oferta enviada",
          ),
        ),
      );

      context.pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $e",
          ),
        ),
      );
    }
  }

  Widget buildCard(
    BuildContext context,
    int figuritaId,
    String name,
    double scale,
    double opacity,
    bool center,
  ) {
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scale: scale,
        child: Container(
          width: 170,
          height: 260,
          decoration: BoxDecoration(
            color: Colors.blueGrey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "#$figuritaId",
                style: TextStyle(
                  fontSize: center ? 42 : 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                name,
                textAlign: TextAlign.center,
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
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (figus.isEmpty) {
      return const Center(
        child: Text(
          "Este usuario no tiene figuritas",
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                "Intercambio con ${widget.username}",
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 8,
              ),
              Text(
                "${widget.username} quiere tu figurita #${widget.requestedFiguritaId} ${widget.requestedFiguritaName}",
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        Expanded(
          child: InfiniteCarouselWidget(
            itemCount: figus.length,
            showSlider: true,
            onChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
            itemBuilder: (
              context,
              index,
              isCenter,
              scale,
              opacity,
            ) {
              return buildCard(
                context,
                figus[index]["figurita_id"],
                figus[index]["name"] ?? "",
                scale,
                opacity,
                isCenter,
              );
            },
          ),
        ),
        ElevatedButton(
          onPressed: sendOffer,
          child: const Text(
            "Quiero esta figurita",
          ),
        ),
        const SizedBox(
          height: 20,
        ),
      ],
    );
  }
}
