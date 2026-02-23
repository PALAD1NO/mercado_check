import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shopping_provider.dart';
import '../models/product.dart';

class CreateListScreen extends StatefulWidget {
  const CreateListScreen({super.key});

  @override
  State<CreateListScreen> createState() => _CreateListScreenState();
}

class _CreateListScreenState extends State<CreateListScreen> {

  final _nameController = TextEditingController();
  final _qtyController = TextEditingController(text: "1");
  final _priceController = TextEditingController();

  void _editItem(BuildContext context, int index, Product item) {
    final name = TextEditingController(text: item.name);
    final qty = TextEditingController(text: item.quantity.toString());
    final price = TextEditingController(text: item.price.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Editar Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: name),
            const SizedBox(height: 8),
            TextField(controller: qty, keyboardType: TextInputType.number),
            const SizedBox(height: 8),
            TextField(controller: price, keyboardType: TextInputType.number),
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
                      quantity: int.tryParse(qty.text) ?? 1,
                      price: double.tryParse(price.text) ?? 0,
                    ));
                Navigator.pop(context);
              },
              child: const Text("Salvar"))
        ],
      ),
    );
  }

  Widget _getPriceIndicator(
      BuildContext context, String name, double currentPrice) {

    final provider = context.read<ShoppingProvider>();
    double? lastPrice;

    for (var session in provider.history.reversed) {
      for (var item in session.items) {
        if (item.name.toLowerCase() == name.toLowerCase()) {
          lastPrice = item.price;
          break;
        }
      }
      if (lastPrice != null) break;
    }

    if (lastPrice == null) return const SizedBox();

    if (currentPrice > lastPrice) {
      return const Icon(Icons.arrow_upward,
          color: Colors.red, size: 16);
    }

    if (currentPrice < lastPrice) {
      return const Icon(Icons.arrow_downward,
          color: Colors.green, size: 16);
    }

    return const Icon(Icons.circle,
        color: Colors.orange, size: 12);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ShoppingProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F1EE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text("Criar Nova Lista",
            style: TextStyle(color: Colors.black)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// ADICIONAR ITEM
            _card(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Adicionar Item",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      _field("Nome", _nameController),
                      const SizedBox(width: 8),
                      _field("Qtd.", _qtyController),
                      const SizedBox(width: 8),
                      _field("Preço", _priceController),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            const Color(0xFFC77B4A),
                      ),
                      onPressed: () {
                        if (_nameController.text.isEmpty) return;

                        provider.addItem(Product(
                          name: _nameController.text,
                          quantity:
                              int.tryParse(_qtyController.text) ?? 1,
                          price:
                              double.tryParse(_priceController.text) ?? 0,
                        ));

                        _nameController.clear();
                        _priceController.clear();
                        _qtyController.text = "1";
                      },
                      child: const Text("Adicionar a Lista"),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// MINHA LISTA
            Expanded(
              child: _card(
                Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text("Minha Lista",
                            style: TextStyle(
                                fontWeight:
                                    FontWeight.bold)),
                        PopupMenuButton<String>(
                          onSelected: (v) {
                            if (v == "resetQty") {
                              provider.resetQuantities();
                            }
                            if (v == "resetPrice") {
                              provider.resetPrices();
                            }
                            if (v == "clear") {
                              provider.clearAll();
                            }
                          },
                          itemBuilder: (_) => const [
                            PopupMenuItem(
                                value: "resetQty",
                                child: Text("Qtd para 1")),
                            PopupMenuItem(
                                value: "resetPrice",
                                child: Text("Zerar preços")),
                            PopupMenuItem(
                                value: "clear",
                                child: Text("Excluir tudo",
                                    style: TextStyle(
                                        color: Colors.red))),
                          ],
                        )
                      ],
                    ),
                    const Divider(),
                    Expanded(
                      child: ListView.builder(
                        itemCount: provider.items.length,
                        itemBuilder: (_, index) {
                          final item =
                              provider.items[index];
                          return ListTile(
                            onTap: () =>
                                _editItem(context, index, item),
                            title: Text(item.name),
                            subtitle: Row(
                              children: [
                                Text(
                                    "${item.quantity}x € ${item.price}"),
                                const SizedBox(width: 6),
                                _getPriceIndicator(
                                    context,
                                    item.name,
                                    item.price),
                              ],
                            ),
                            trailing: IconButton(
                              icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.brown),
                              onPressed: () =>
                                  provider.removeItem(index),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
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

  Widget _field(String hint,
      TextEditingController controller) {
    return Expanded(
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor:
              const Color(0xFFF3F1EE),
          border: OutlineInputBorder(
              borderRadius:
                  BorderRadius.circular(12),
              borderSide:
                  BorderSide.none),
        ),
      ),
    );
  }
}