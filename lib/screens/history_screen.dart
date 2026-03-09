import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/shopping_provider.dart';
import '../models/product.dart';
import '../models/shopping_session.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  void _reuseList(BuildContext context, ShoppingSession session) {
    final provider = context.read<ShoppingProvider>();

    for (var item in session.items) {
      provider.addItem(
        Product(
          name: item.name,
          quantity: item.quantity,
          price: 0,
        ),
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Lista reutilizada com preços zerados")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Historico",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/background.png",
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.25)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ListView.builder(
              itemCount: provider.history.length,
              itemBuilder: (context, index) {
                final session = provider.history[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 6)
                    ],
                  ),
                  child: Column(
                    children: [

                      /// HEADER DO CARD
                      ListTile(
                        leading: const Icon(
                          Icons.storefront,
                          color: Colors.green,
                        ),
                        title: Text(
                          session.marketName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFE7DE),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.calendar_today,
                                  size: 14,
                                  color: Colors.black54,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  DateFormat('dd/MM/yyyy')
                                      .format(session.date),
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ),
                        trailing: Text(
                          "€ ${session.total.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),

                      const Divider(),

                      /// BOTÕES SEM PRECISAR EXPANDIR
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16),
                        child: Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceEvenly,
                          children: [

                            /// REUTILIZAR
                            ElevatedButton.icon(
                              icon: const Icon(Icons.refresh),
                              label: const Text("Reutilizar"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                              onPressed: () =>
                                  _reuseList(context, session),
                            ),

                            /// REMOVER
                            ElevatedButton.icon(
                              icon: const Icon(Icons.delete),
                              label: const Text("Remover"),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              onPressed: () {
                                provider.history.removeAt(index);
                                provider.notifyListeners();
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      /// EXPANSÃO DOS ITENS
                      ExpansionTile(
                        title: const Text(
                          "Ver itens",
                          style: TextStyle(fontSize: 14),
                        ),
                        children: [
                          const Divider(),

                          ...session.items.map(
                            (item) => Column(
                              children: [
                                ListTile(
                                  dense: true,
                                  title: Text(item.name),
                                  subtitle: Text(
                                    "${item.quantity} x €${item.price.toStringAsFixed(2)}",
                                  ),
                                ),
                                const Divider(height: 1),
                              ],
                            ),
                          ),

                          const SizedBox(height: 10),
                        ],
                      ),
                    ],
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