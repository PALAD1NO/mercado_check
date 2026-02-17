import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:intl/intl.dart';

void main() => runApp(MercadoCheckApp());

class MercadoCheckApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF0F4FF),
        useMaterial3: true,
      ),
      home: MainNavigationScreen(),
    );
  }
}

// --- MODELOS DE DADOS ---
class Product {
  String name;
  int quantity;
  double price;
  bool isChecked;

  Product({required this.name, required this.quantity, required this.price, this.isChecked = false});

  Map<String, dynamic> toJson() => {'name': name, 'quantity': quantity, 'price': price, 'isChecked': isChecked};
  factory Product.fromJson(Map<String, dynamic> json) => Product(
    name: json['name'],
    quantity: json['quantity'],
    price: json['price'],
    isChecked: json['isChecked'] ?? false,
  );
}

class ShoppingSession {
  String id;
  DateTime date;
  String marketName;
  List<Product> items;
  double total;

  ShoppingSession({required this.id, required this.date, required this.marketName, required this.items, required this.total});

  Map<String, dynamic> toJson() => {
    'id': id,
    'date': date.toIso8601String(),
    'marketName': marketName,
    'items': items.map((i) => i.toJson()).toList(),
    'total': total,
  };

  factory ShoppingSession.fromJson(Map<String, dynamic> json) => ShoppingSession(
    id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
    date: DateTime.parse(json['date']),
    marketName: json['marketName'],
    items: (json['items'] as List).map((i) => Product.fromJson(i)).toList(),
    total: json['total'],
  );
}

// --- NAVEGAÇÃO ---
class MainNavigationScreen extends StatefulWidget {
  @override
  _MainNavigationScreenState createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;
  void _switchTab(int index) => setState(() => _currentIndex = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _currentIndex == 0 
          ? ShoppingListScreen() 
          : HistoryScreen(onReuse: () => _switchTab(0)),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _switchTab,
        selectedItemColor: const Color(0xFF2D5AF0),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Lista Atual'),
          BottomNavigationBarItem(icon: Icon(Icons.history), label: 'Histórico'),
        ],
      ),
    );
  }
}

// --- TELA DA LISTA ATUAL ---
class ShoppingListScreen extends StatefulWidget {
  @override
  _ShoppingListScreenState createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  List<Product> _items = [];
  List<ShoppingSession> _history = [];
  final _limitController = TextEditingController(text: "50.00");
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController(text: "1");

  @override
  void initState() { super.initState(); _loadAllData(); }

  Future<void> _loadAllData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedItems = prefs.getString('shopping_list');
    final String? savedLimit = prefs.getString('limit_value');
    final String? savedHistory = prefs.getString('shopping_history');

    setState(() {
      if (savedItems != null) _items = (json.decode(savedItems) as List).map((i) => Product.fromJson(i)).toList();
      if (savedLimit != null) _limitController.text = savedLimit;
      if (savedHistory != null) _history = (json.decode(savedHistory) as List).map((h) => ShoppingSession.fromJson(h)).toList();
    });
  }

  Future<void> _saveCurrentData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shopping_list', json.encode(_items.map((i) => i.toJson()).toList()));
    await prefs.setString('limit_value', _limitController.text);
  }

  // --- FUNÇÕES DE MANIPULAÇÃO EM MASSA ---
  void _clearAllItems() {
    setState(() => _items.clear());
    _saveCurrentData();
  }

  void _resetPrices() {
    setState(() {
      for (var item in _items) {
        item.price = 0.0;
      }
    });
    _saveCurrentData();
  }

  void _resetQuantities() {
    setState(() {
      for (var item in _items) {
        item.quantity = 1;
      }
    });
    _saveCurrentData();
  }

  // --- FIM DAS FUNÇÕES EM MASSA ---

  Widget _getPriceIndicator(String name, double currentPrice) {
    if (name.isEmpty || currentPrice == 0) return const SizedBox();
    double? lastPrice;
    for (var session in _history.reversed) {
      for (var item in session.items) {
        if (item.name.trim().toLowerCase() == name.trim().toLowerCase()) {
          lastPrice = item.price;
          break;
        }
      }
      if (lastPrice != null) break;
    }
    if (lastPrice == null) return const SizedBox();
    if (currentPrice > lastPrice) return const Icon(Icons.arrow_upward, color: Colors.red, size: 16);
    if (currentPrice < lastPrice) return const Icon(Icons.arrow_downward, color: Colors.green, size: 16);
    return const Icon(Icons.circle, color: Colors.amber, size: 10);
  }

  void _addItem() {
    if (_nameController.text.isEmpty) return;
    setState(() {
      _items.add(Product(
        name: _nameController.text,
        quantity: int.tryParse(_qtyController.text) ?? 1,
        price: double.tryParse(_priceController.text.replaceAll(',', '.')) ?? 0.0,
      ));
      _nameController.clear(); _priceController.clear(); _qtyController.text = "1";
    });
    _saveCurrentData();
  }

  void _editItem(int index) {
    final item = _items[index];
    final editName = TextEditingController(text: item.name);
    final editPrice = TextEditingController(text: item.price.toString());
    final editQty = TextEditingController(text: item.quantity.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Editar Item"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStyledField("Nome", editName, isNumeric: false),
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _buildStyledField("Qtd", editQty)),
              const SizedBox(width: 10),
              Expanded(child: _buildStyledField("Preço (€)", editPrice)),
            ]),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () {
            setState(() {
              item.name = editName.text;
              item.quantity = int.tryParse(editQty.text) ?? 1;
              item.price = double.tryParse(editPrice.text.replaceAll(',', '.')) ?? 0.0;
            });
            _saveCurrentData();
            Navigator.pop(context);
          }, child: const Text("Salvar")),
        ],
      ),
    );
  }

  void _finishPurchase() {
    if (_items.isEmpty) return;
    final marketController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Finalizar Compra"),
        content: _buildStyledField("Nome do Mercado", marketController, isNumeric: false),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(onPressed: () async {
            final prefs = await SharedPreferences.getInstance();
            _history.add(ShoppingSession(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              date: DateTime.now(), 
              marketName: marketController.text.isEmpty ? "Mercado Geral" : marketController.text, 
              items: List.from(_items), 
              total: _items.fold(0, (sum, item) => sum + (item.price * item.quantity))
            ));
            await prefs.setString('shopping_history', json.encode(_history.map((h) => h.toJson()).toList()));
            setState(() => _items.clear());
            _saveCurrentData();
            Navigator.pop(context);
          }, child: const Text("Finalizar")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double totalSpent = _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
    double limit = double.tryParse(_limitController.text) ?? 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text("Mercado Check V2.0", style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Definir valor limite", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(child: _buildStyledField("Limite (€)", _limitController, onChanged: (v) => _saveCurrentData())),
                      const SizedBox(width: 20),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text("€ ${totalSpent.toStringAsFixed(2)}", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: totalSpent > limit ? Colors.red : Colors.green)),
                          Text("Restante: € ${(limit - totalSpent).toStringAsFixed(2)}", style: const TextStyle(fontSize: 12)),
                        ],
                      )),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Adicionar Item", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(flex: 2, child: _buildStyledField("Nome", _nameController, isNumeric: false, onChanged: (v) => setState(() {}))),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStyledField("Qtd", _qtyController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStyledField("Preço", _priceController, onChanged: (v) => setState(() {}))),
                  ]),
                  if(_nameController.text.isNotEmpty) 
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          const Text("Comparação: ", style: TextStyle(fontSize: 10, color: Colors.grey)),
                          _getPriceIndicator(_nameController.text, double.tryParse(_priceController.text) ?? 0),
                        ],
                      ),
                    ),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _addItem, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D5AF0)), child: const Text("Adicionar", style: TextStyle(color: Colors.white)))),
                ],
              ),
            ),
          ),
          Expanded(child: Padding(
            padding: const EdgeInsets.all(16),
            child: _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("Minha Lista", style: TextStyle(fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        IconButton(icon: const Icon(Icons.check_circle, color: Colors.green), onPressed: _finishPurchase),
                        PopupMenuButton<String>(
                          onSelected: (value) {
                            if (value == 'clear') _clearAllItems();
                            if (value == 'zero_prices') _resetPrices();
                            if (value == 'reset_qty') _resetQuantities();
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'reset_qty', child: Text("Qtd para 1")),
                            const PopupMenuItem(value: 'zero_prices', child: Text("Zerar Preços")),
                            const PopupMenuItem(value: 'clear', child: Text("Apagar Tudo", style: TextStyle(color: Colors.red))),
                          ],
                        ),
                      ],
                    ),
                  ]),
                  const Divider(),
                  Expanded(child: ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => _editItem(index),
                        leading: Checkbox(value: item.isChecked, onChanged: (v) { setState(() => item.isChecked = v!); _saveCurrentData(); }),
                        title: Text(item.name),
                        subtitle: Row(
                          children: [
                            Text("${item.quantity}x € ${item.price.toStringAsFixed(2)}"),
                            const SizedBox(width: 5),
                            _getPriceIndicator(item.name, item.price),
                          ],
                        ),
                        trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () { setState(() => _items.removeAt(index)); _saveCurrentData(); }),
                      );
                    },
                  )),
                ],
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)]), child: child);
  }

  Widget _buildStyledField(String hint, TextEditingController controller, {bool isNumeric = true, Function(String)? onChanged}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        onChanged: onChanged,
        decoration: InputDecoration(hintText: hint, border: InputBorder.none, contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
      ),
    );
  }
}

// --- TELA DE HISTÓRICO ---
class HistoryScreen extends StatefulWidget {
  final VoidCallback onReuse;
  const HistoryScreen({required this.onReuse});

  @override
  _HistoryScreenState createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<ShoppingSession> _history = [];

  @override
  void initState() { super.initState(); _loadHistory(); }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedHistory = prefs.getString('shopping_history');
    if (savedHistory != null) {
      setState(() {
        _history = (json.decode(savedHistory) as List).map((h) => ShoppingSession.fromJson(h)).toList();
        _history = _history.reversed.toList();
      });
    }
  }

  Future<void> _deleteSession(int index) async {
    setState(() => _history.removeAt(index));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shopping_history', json.encode(_history.reversed.map((h) => h.toJson()).toList()));
  }

  Future<void> _reuseList(ShoppingSession session) async {
    final prefs = await SharedPreferences.getInstance();
    List<Product> newItems = session.items.map((i) => Product(name: i.name, quantity: i.quantity, price: i.price, isChecked: false)).toList();
    await prefs.setString('shopping_list', json.encode(newItems.map((i) => i.toJson()).toList()));
    widget.onReuse();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Histórico")),
      body: _history.isEmpty ? const Center(child: Text("Histórico vazio")) : ListView.builder(
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final session = _history[index];
          return Card(
            margin: const EdgeInsets.all(10),
            child: ExpansionTile(
              title: Text(session.marketName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(session.date)),
              trailing: Text("€ ${session.total.toStringAsFixed(2)}"),
              children: [
                ...session.items.map((i) => ListTile(title: Text(i.name), trailing: Text("€ ${i.price}"))).toList(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton.icon(onPressed: () => _reuseList(session), icon: const Icon(Icons.refresh), label: const Text("Repetir Lista")),
                    TextButton.icon(onPressed: () => _deleteSession(index), icon: const Icon(Icons.delete, color: Colors.red), label: const Text("Excluir", style: TextStyle(color: Colors.red))),
                  ],
                )
              ],
            ),
          );
        },
      ),
    );
  }
}