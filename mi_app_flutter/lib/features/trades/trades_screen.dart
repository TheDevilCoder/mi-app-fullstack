import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/trade.dart';
import '../../services/trade_service.dart';
import '../../services/home_service.dart';

class TradesScreen extends StatefulWidget {
  const TradesScreen({super.key});

  @override
  State<TradesScreen> createState() => _TradesScreenState();
}

class _TradesScreenState extends State<TradesScreen>
    with SingleTickerProviderStateMixin {
  late TabController tabController;

  List<Trade> sent = [];
  List<Trade> received = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();

    tabController = TabController(
      length: 2,
      vsync: this,
    );

    loadTrades();
    markTradeNotificationsAsRead();
  }

  Future<void> loadTrades() async {
    try {
      final sentData = await TradeService.getSent();
      final receivedData = await TradeService.getReceived();

      if (!mounted) return;

      setState(() {
        sent = sentData;
        received = receivedData;
        loading = false;
      });
    } catch (e) {
      debugPrint(
        "ERROR LOAD TRADES: $e",
      );

      setState(() {
        loading = false;
      });
    }
  }

  Future<void> markTradeNotificationsAsRead() async {
    try {
      await HomeService.markTradeEventsAsRead();
    } catch (e) {
      debugPrint(
        "ERROR MARK TRADE EVENTS AS READ: $e",
      );
    }
  }

  Future<void> completeTrade(
    int tradeId,
  ) async {
    try {
      await TradeService.completeTrade(
        tradeId,
      );

      await loadTrades();
    } catch (e) {
      debugPrint(
        "ERROR COMPLETE TRADE: $e",
      );
    }
  }

  Future<void> rejectTrade(
    int tradeId,
  ) async {
    try {
      await TradeService.rejectTrade(
        tradeId: tradeId,
      );

      await loadTrades();
    } catch (e) {
      debugPrint(
        "ERROR REJECT TRADE: $e",
      );
    }
  }

  Future<void> confirmTrade(
    int tradeId,
    bool accept,
  ) async {
    try {
      await TradeService.confirmTrade(
        tradeId: tradeId,
        accept: accept,
      );

      await loadTrades();
    } catch (e) {
      debugPrint(
        "ERROR CONFIRM TRADE: $e",
      );
    }
  }

  void openTradeOffer(
    Trade trade,
  ) {
    context.push(
      "/trade-offer",
      extra: {
        "tradeId": trade.id,
        "userId": trade.fromUserId,
        "username": trade.fromUsername,
        "requestedFiguritaId": trade.requestedFiguritaId,
        "requestedFiguritaName": trade.requestedFiguritaName,
      },
    );
  }

  void openUserFigus(
    Trade trade,
    bool isReceived,
  ) {
    context.push(
      '/users-figus',
      extra: {
        "userId": isReceived ? trade.fromUserId : trade.toUserId,
        "username": isReceived ? trade.fromUsername : trade.toUsername,
      },
    );
  }

  Widget buildTradeCard(
    Trade trade,
    bool isReceived,
  ) {
    final isPending = trade.status == "pending";

    final isWaitingConfirmation = trade.status == "waiting_confirmation";

    final isAccepted = trade.status == "accepted";

    final isCompleted = trade.status == "completed";

    final isRejected = trade.status == "rejected";

    final isCancelled = trade.status == "cancelled";

    return Card(
      margin: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Trade #${trade.id}",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              isReceived
                  ? "${trade.fromUsername} quiere tu figurita:"
                  : "Pediste a ${trade.toUsername}:",
            ),

            const SizedBox(
              height: 6,
            ),

            Text(
              "🎴 ${trade.requestedFiguritaName}",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            if (trade.offeredFiguritaName != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  "Ofrece: ${trade.offeredFiguritaName}",
                ),
              ),

            const SizedBox(
              height: 8,
            ),

            Text(
              "Estado: ${trade.status}",
            ),

            const SizedBox(
              height: 16,
            ),
            if (!isCompleted && !isRejected && !isCancelled)
              OutlinedButton.icon(
                onPressed: () {
                  if (isReceived && isPending) {
                    openTradeOffer(
                      trade,
                    );
                  } else {
                    openUserFigus(
                      trade,
                      isReceived,
                    );
                  }
                },
                icon: const Icon(
                  Icons.collections,
                ),
                label: Text(
                  isReceived && isPending
                      ? "Elegir figurita"
                      : isReceived
                          ? "Ver figus de ${trade.fromUsername}"
                          : "Ver figus de ${trade.toUsername}",
                ),
              ),

            const SizedBox(
              height: 8,
            ),

            // Usuario B recibe solicitud
            if (isReceived && isPending)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        openTradeOffer(
                          trade,
                        );
                      },
                      child: const Text(
                        "Responder",
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        rejectTrade(
                          trade.id,
                        );
                      },
                      child: const Text(
                        "Rechazar",
                      ),
                    ),
                  ),
                ],
              ),

            // Usuario A confirma contraoferta
            if (!isReceived && isWaitingConfirmation)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        confirmTrade(
                          trade.id,
                          true,
                        );
                      },
                      child: const Text(
                        "Confirmar",
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        confirmTrade(
                          trade.id,
                          false,
                        );
                      },
                      child: const Text(
                        "Cancelar",
                      ),
                    ),
                  ),
                ],
              ),

            // Usuario A completa
            if (!isReceived && isAccepted)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    completeTrade(
                      trade.id,
                    );
                  },
                  child: const Text(
                    "Completar intercambio",
                  ),
                ),
              ),

            if (isCompleted)
              const Text(
                "✅ Intercambio completado",
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (isRejected)
              const Text(
                "❌ Intercambio rechazado",
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),

            if (isCancelled)
              const Text(
                "⚠️ Intercambio cancelado",
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return Column(
      children: [
        TabBar(
          controller: tabController,
          tabs: const [
            Tab(
              text: "Recibidos",
            ),
            Tab(
              text: "Enviados",
            ),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: tabController,
            children: [
              ListView(
                padding: const EdgeInsets.all(12),
                children: received
                    .map(
                      (trade) => buildTradeCard(
                        trade,
                        true,
                      ),
                    )
                    .toList(),
              ),
              ListView(
                padding: const EdgeInsets.all(12),
                children: sent
                    .map(
                      (trade) => buildTradeCard(
                        trade,
                        false,
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
