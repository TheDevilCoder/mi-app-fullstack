import 'package:flutter/material.dart';
import '../../services/store_service.dart';
import 'package:go_router/go_router.dart';

class StoreScreen extends StatefulWidget {
  const StoreScreen({super.key});

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final StoreService service = StoreService();

  List items = [];

  bool loading = true;
  bool buying = false;
  String? error;

  @override
  void initState() {
    super.initState();

    loadStore();
  }

  Future<void> loadStore() async {
    try {
      setState(() {
        loading = true;
        error = null;
      });

      final data = await service.getStore();

      debugPrint(
        "STORE DATA => $data",
      );

      setState(() {
        items = data;
        loading = false;
      });
    } catch (e) {
      debugPrint(
        "STORE ERROR => $e",
      );

      setState(() {
        items = [];
        loading = false;
        error = "No se pudo cargar la tienda";
      });
    }
  }

  Future<void> buyItem(dynamic item) async {
    if (buying) return;

    final packQty = item["pack_quantity"] ?? 0;

    final price = item["price_usd"] ?? 0;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text(
            "Confirmar compra",
          ),
          content: Text(
            "¿Comprar $packQty packs por USD $price?",
          ),
          actions: [
            TextButton(
              onPressed: () => context.pop(false),
              // onPressed: () => Navigator.pop(
              //   context,
              //   false,
              // ),
              child: const Text(
                "Cancelar",
              ),
            ),
            ElevatedButton(
              onPressed: () => context.pop(true),
              // onPressed: () => Navigator.pop(
              //   context,
              //   true,
              // ),
              child: const Text(
                "Aceptar",
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      buying = true;
    });

    try {
      final result = await service.buyPacks(
        packQuantity: packQty,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result["message"] ?? "Compra realizada",
          ),
        ),
      );

      await loadStore();
    }

    // catch (e) {
    //   if (!mounted) return;

    //   ScaffoldMessenger.of(context).showSnackBar(
    //     SnackBar(
    //       content: Text(
    //         "Error: $e",
    //       ),
    //     ),
    //   );
    // }
    //
    //
    //====================================================
    catch (e, stack) {
      debugPrint("🔥 BUY ERROR => $e");

      debugPrint(
        stack.toString(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Error: $e",
          ),
        ),
      );
    }
    //====================================================
    finally {
      if (mounted) {
        setState(() {
          buying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    debugPrint(
      "🔥 STORE BUILD EJECUTADO",
    );

    debugPrint(
      "🔥 ITEMS => $items",
    );

    debugPrint(
      "🔥 LOADING => $loading",
    );

    debugPrint(
      "🔥 ERROR => $error",
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Tienda",
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            color: Colors.black12,
            child: const Text(
              "STORE SCREEN ACTIVA",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          if (loading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (error != null)
            Expanded(
              child: Center(
                child: Text(
                  error!,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ),
            )
          else if (items.isEmpty)
            const Expanded(
              child: Center(
                child: Text(
                  "NO HAY ITEMS EN STORE",
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),
              ),
            )
          else
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];

                  return Card(
                    child: InkWell(
                      onTap: buying ? null : () => buyItem(item),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.inventory_2,
                            size: 50,
                          ),
                          const SizedBox(
                            height: 8,
                          ),
                          Text(
                            item["title"] ?? "Pack",
                          ),
                          Text(
                            "\$ ${item["price_usd"] ?? 0}",
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
