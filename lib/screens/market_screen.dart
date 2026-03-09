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
  final _limitController = TextEditingController();

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_initialized) {
      final provider = context.read<ShoppingProvider>();
      _limitController.text =
          provider.limit == 0 ? "" : provider.limit.toString();
      _initialized = true;
    }
  }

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
            TextField(
              controller: qty,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: price,
              keyboardType: TextInputType.number,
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
                        name: name.text,
                        quantity: int.tryParse(qty.text) ?? 1,
                        price: double.tryParse(price.text) ?? 0,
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
    final marketController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Nome do Mercado"),
        content: TextField(
          controller: marketController,
          decoration:
              const InputDecoration(hintText: "Digite o nome do mercado"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancelar")),
          ElevatedButton(
              onPressed: () {
                context
                    .read<ShoppingProvider>()
                    .finishPurchase(marketController.text);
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

    double percent =
        provider.limit == 0 ? 0 : (provider.total / provider.limit).clamp(0, 1);

    double exceeded = provider.total - provider.limit;

    Color progressColor = Colors.green;
    if (provider.total > provider.limit) {
      progressColor = Colors.red;
    } else if (percent > 0.8) {
      progressColor = Colors.orange;
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "No Mercado",
          style: TextStyle(
              color: Colors.black, fontWeight: FontWeight.bold),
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
            child: Container(color: Colors.black.withOpacity(0.30)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [

                /// CARD LIMITE
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Limite de Gastos",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _limitController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: "Valor limite",
                                filled: true,
                                fillColor: const Color(0xFFF3F1EE),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: (value) {
                                provider.setLimit(
                                    double.tryParse(value) ?? 0);
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  "Atual: € ${provider.total.toStringAsFixed(2)}",
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                provider.total <= provider.limit
                                    ? Text(
                                        "Restante: € ${provider.remaining.toStringAsFixed(2)}",
                                        style:
                                            const TextStyle(fontSize: 12),
                                      )
                                    : Text(
                                        "Excedeu: € ${exceeded.toStringAsFixed(2)}",
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Colors.red,
                                            fontWeight: FontWeight.bold),
                                      ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: LinearProgressIndicator(
                          value: percent,
                          minHeight: 14,
                          backgroundColor: Colors.grey.shade300,
                          color: progressColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                /// CARD ADICIONAR ITEM
                _card(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Adicionar Item",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _field("Nome", _nameController,
                              keyboardType: TextInputType.text),
                          const SizedBox(width: 8),
                          _field("Qtd.", _qtyController,
                              keyboardType: TextInputType.number),
                          const SizedBox(width: 8),
                          _field("Preço", _priceController,
                              keyboardType: TextInputType.number),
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
                                price:
                                    double.tryParse(_priceController.text) ??
                                        0,
                              ),
                            );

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

                /// LISTA
                Expanded(
                  child: _card(
                    ListView.builder(
                      itemCount: provider.items.length,
                      itemBuilder: (_, index) {
                        final item = provider.items[index];
                        return ListTile(
                          onTap: () =>
                              _editItem(context, index, item),
                          title: Text(item.name),
                          subtitle:
                              Text("${item.quantity}x € ${item.price}"),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.brown),
                            onPressed: () =>
                                provider.removeItem(index),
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
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7C9C8E),
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: provider.items.isEmpty
                        ? null
                        : () => _finishPurchase(context),
                    child: const Text("Finalizar Compra"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6)
        ],
      ),
      child: child,
    );
  }

  Widget _field(
    String hint,
    TextEditingController controller, {
    required TextInputType keyboardType,
  }) {
    return Expanded(
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: const Color(0xFFF3F1EE),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}