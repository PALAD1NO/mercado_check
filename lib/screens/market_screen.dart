import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../models/product.dart';

class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  final _nameController = TextEditingController();
  final _qtyController = TextEditingController(text: "1");
  final _priceController = TextEditingController();

  void _editItem(BuildContext context, int index, Product item) {
    final name = TextEditingController(text: item.name);
    final qty =
        TextEditingController(text: item.quantity.toString());
    final price =
        TextEditingController(text: item.price.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Editar Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name),
            const SizedBox(height: 8),
            TextField(
                controller: qty,
                keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(
                controller: price,
                keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar")),
          ElevatedButton(
              onPressed: () {
                context.read<ShoppingProvider>().updateItem(
                      index,
                      Product(
                        name: name.text,
                        quantity:
                            int.tryParse(qty.text) ?? 1,
                        price:
                            double.tryParse(price.text) ??
                                0,
                      ),
                    );
                Navigator.pop(context);
              },
              child: const Text("Salvar"))
        ],
      ),
    );
  }

  void _finishPurchase(BuildContext context) {
    final marketController =
        TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nome do Mercado"),
        content: TextField(
          controller: marketController,
          decoration: const InputDecoration(
              hintText:
                  "Digite o nome do mercado"),
        ),
        actions: [
          TextButton(
              onPressed: () =>
                  Navigator.pop(context),
              child: const Text("Cancelar")),
          ElevatedButton(
              onPressed: () {
                context
                    .read<ShoppingProvider>()
                    .finishPurchase(
                        marketController.text);

                Navigator.pop(context);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content: Text(
                        "Compra salva com sucesso"),
                  ),
                );
              },
              child: const Text("Salvar"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider =
        context.watch<ShoppingProvider>();

    final limitController =
        TextEditingController(
            text: provider.limit.toString());

    double percent = provider.limit == 0
        ? 0
        : (provider.total / provider.limit)
            .clamp(0, 1);

    double exceeded =
        provider.total - provider.limit;

    Color progressColor = Colors.green;
    if (provider.total > provider.limit) {
      progressColor = Colors.red;
    } else if (percent > 0.8) {
      progressColor = Colors.orange;
    }

    return Scaffold(
      backgroundColor:
          const Color(0xFFF3F1EE),
      appBar: AppBar(
        backgroundColor:
            Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "No Mercado",
          style:
              TextStyle(color: Colors.black),
        ),
      ),
      body: Padding(
        padding:
            const EdgeInsets.all(16),
        child: Column(
          children: [

            /// CARD LIMITE DE GASTOS
            _card(
              Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Limite de Gastos",
                    style: TextStyle(
                        fontWeight:
                            FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  /// LINHA SUPERIOR (50% / 50%)
                  Row(
                    children: [

                      /// METADE ESQUERDA – CAMPO LIMITE
                      Expanded(
                        child: TextField(
                          controller:
                              limitController,
                          keyboardType:
                              TextInputType
                                  .number,
                          decoration:
                              InputDecoration(
                            hintText:
                                "Valor limite",
                            filled: true,
                            fillColor:
                                const Color(
                                    0xFFF3F1EE),
                            border:
                                OutlineInputBorder(
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                          12),
                              borderSide:
                                  BorderSide
                                      .none,
                            ),
                          ),
                          onChanged:
                              (value) {
                            provider.setLimit(
                                double.tryParse(
                                        value) ??
                                    0);
                          },
                        ),
                      ),

                      const SizedBox(width: 16),

                      /// METADE DIREITA – INFORMAÇÕES
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .end,
                          children: [
                            Text(
                              "Atual: € ${provider.total.toStringAsFixed(2)}",
                              style: const TextStyle(
                                  fontWeight:
                                      FontWeight
                                          .bold),
                            ),
                            const SizedBox(
                                height: 4),
                            if (provider
                                    .total <=
                                provider.limit)
                              Text(
                                "Restante: € ${provider.remaining.toStringAsFixed(2)}",
                                style:
                                    const TextStyle(
                                        fontSize:
                                            12),
                              )
                            else
                              Text(
                                "Excedeu: € ${exceeded.toStringAsFixed(2)}",
                                style: const TextStyle(
                                    fontSize: 12,
                                    color:
                                        Colors.red,
                                    fontWeight:
                                        FontWeight
                                            .bold),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  /// BARRA DE PROGRESSO
                  LinearProgressIndicator(
                    value: percent,
                    color: progressColor,
                    minHeight: 10,
                    backgroundColor:
                        Colors.grey.shade300,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// RESTANTE DA TELA (inalterado)
            Expanded(
              child: _card(
                ListView.builder(
                  itemCount:
                      provider.items.length,
                  itemBuilder:
                      (_, index) {
                    final item =
                        provider.items[index];
                    return ListTile(
                      onTap: () =>
                          _editItem(
                              context,
                              index,
                              item),
                      leading: Checkbox(
                        value:
                            item.isChecked,
                        onChanged: (v) {
                          item.isChecked =
                              v ?? false;
                          provider
                              .notifyListeners();
                        },
                      ),
                      title:
                          Text(item.name),
                      subtitle: Text(
                          "${item.quantity}x € ${item.price}"),
                      trailing:
                          IconButton(
                        icon: const Icon(
                            Icons
                                .delete_outline,
                            color: Colors
                                .brown),
                        onPressed: () =>
                            provider
                                .removeItem(
                                    index),
                      ),
                    );
                  },
                ),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      const Color(
                          0xFF7C9C8E),
                  padding:
                      const EdgeInsets
                          .symmetric(
                              vertical:
                                  14),
                ),
                onPressed: provider
                        .items
                        .isEmpty
                    ? null
                    : () =>
                        _finishPurchase(
                            context),
                child: const Text(
                    "Finalizar Compra"),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding:
          const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
              color: Colors.black12,
              blurRadius: 6)
        ],
      ),
      child: child,
    );
  }
}