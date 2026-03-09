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
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: "1");

  void _editItem(BuildContext context, int index, Product product) {
    final nameController = TextEditingController(text: product.name);
    final qtyController =
        TextEditingController(text: product.quantity.toString());
    final priceController =
        TextEditingController(text: product.price.toString());

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Editar Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Nome"),
            ),
            TextField(
              controller: qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Quantidade"),
            ),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Preço"),
            ),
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
                        name: nameController.text,
                        quantity: int.tryParse(qtyController.text) ?? 1,
                        price: double.tryParse(priceController.text) ?? 0,
                      ),
                    );
                Navigator.pop(context);
              },
              child: const Text("Salvar"))
        ],
      ),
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
          "Criar Nova Lista",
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
            child: Column(
              children: [

                /// CARD ADICIONAR ITEM
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 6)
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Adicionar Item",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                hintText: "Nome",
                                filled: true,
                                fillColor: const Color(0xFFF3F1EE),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 1,
                            child: TextField(
                              controller: _qtyController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: "Qtd.",
                                filled: true,
                                fillColor: const Color(0xFFF3F1EE),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFC77B4A),
                          ),
                          onPressed: () {
                            if (_nameController.text.isEmpty) return;

                            provider.addItem(
                              Product(
                                name: _nameController.text,
                                quantity:
                                    int.tryParse(_qtyController.text) ?? 1,
                                price: 0,
                              ),
                            );

                            _nameController.clear();
                            _qtyController.text = "1";
                          },
                          child: const Text("Adicionar à Lista"),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                /// LISTA DE ITENS
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.92),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 6)
                      ],
                    ),
                    child: ListView.builder(
                      itemCount: provider.items.length,
                      itemBuilder: (_, index) {
                        final item = provider.items[index];

                        return ListTile(
                          onTap: () => _editItem(context, index, item),
                          title: Text(item.name),
                          subtitle:
                              Text("${item.quantity} unidade(s)"),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.brown,
                            ),
                            onPressed: () =>
                                provider.removeItem(index),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}