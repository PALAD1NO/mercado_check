import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/shopping_provider.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();
    final history = provider.history.reversed.toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F1EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Histórico",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: history.isEmpty
          ? const Center(child: Text("Histórico vazio"))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView.builder(
                itemCount: history.length,
                itemBuilder: (_, index) {
                  final session = history[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6)
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.marketName,
                          style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('dd/MM/yyyy')
                              .format(session.date),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "€ ${session.total.toStringAsFixed(2)}",
                          style: const TextStyle(
                              fontWeight:
                                  FontWeight.bold),
                        ),
                        const SizedBox(height: 12),

                        /// BOTÕES
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  context
                                      .read<ShoppingProvider>()
                                      .reuseList(session);

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          "Lista reutilizada"),
                                    ),
                                  );
                                },
                                style:
                                    OutlinedButton.styleFrom(
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            12),
                                  ),
                                ),
                                child:
                                    const Text("Reutilizar"),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  provider.history
                                      .remove(session);
                                  provider.saveData();
                                  provider
                                      .notifyListeners();

                                  ScaffoldMessenger.of(context)
                                      .showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          "Removido do histórico"),
                                    ),
                                  );
                                },
                                style:
                                    OutlinedButton.styleFrom(
                                  foregroundColor:
                                      Colors.red,
                                  shape:
                                      RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(
                                            12),
                                  ),
                                ),
                                child:
                                    const Text("Remover"),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}