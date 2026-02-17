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
  DateTime date;
  String marketName;
  List<Product> items;
  double total;

  ShoppingSession({required this.date, required this.marketName, required this.items, required this.total});

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'marketName': marketName,
    'items': items.map((i) => i.toJson()).toList(),
    'total': total,
  };

  factory ShoppingSession.fromJson(Map<String, dynamic> json) => ShoppingSession(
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
  final List<Widget> _screens = [ShoppingListScreen(), HistoryScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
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
  final _limitController = TextEditingController(text: "50.00");
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _qtyController = TextEditingController(text: "1");

  @override
  void initState() { super.initState(); _loadData(); }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('shopping_list', json.encode(_items.map((i) => i.toJson()).toList()));
    await prefs.setString('limit_value', _limitController.text);
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final String? savedItems = prefs.getString('shopping_list');
    final String? savedLimit = prefs.getString('limit_value');
    if (savedItems != null) {
      setState(() {
        _items = (json.decode(savedItems) as List).map((i) => Product.fromJson(i)).toList();
        if (savedLimit != null) _limitController.text = savedLimit;
      });
    }
  }

  double get _totalSpent => _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  double get _limit => double.tryParse(_limitController.text) ?? 0.0;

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
    _saveData();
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
            _saveData();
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
            final String? savedHistory = prefs.getString('shopping_history');
            List<ShoppingSession> history = [];
            if (savedHistory != null) {
              history = (json.decode(savedHistory) as List).map((h) => ShoppingSession.fromJson(h)).toList();
            }
            history.add(ShoppingSession(date: DateTime.now(), marketName: marketController.text.isEmpty ? "Mercado Geral" : marketController.text, items: List.from(_items), total: _totalSpent));
            await prefs.setString('shopping_history', json.encode(history.map((h) => h.toJson()).toList()));
            setState(() => _items.clear());
            _saveData();
            Navigator.pop(context);
          }, child: const Text("Finalizar")),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mercado Check", style: TextStyle(fontWeight: FontWeight.bold)), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildCard(
              child: Row(
                children: [
                  Expanded(child: _buildStyledField("Limite (€)", _limitController, onChanged: (v) => _saveData())),
                  const SizedBox(width: 20),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("Gasto / Disponível", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text("€ ${_totalSpent.toStringAsFixed(2)}", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _totalSpent > _limit ? Colors.red : Colors.green)),
                      Text("€ ${(_limit - _totalSpent).toStringAsFixed(2)}", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                    ],
                  )),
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
                  const Text("Adicionar Item", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(flex: 2, child: _buildStyledField("Nome", _nameController, isNumeric: false)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStyledField("Qtd", _qtyController)),
                    const SizedBox(width: 8),
                    Expanded(child: _buildStyledField("Preço", _priceController)),
                  ]),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _addItem, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF2D5AF0), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("Adicionar à Lista", style: TextStyle(color: Colors.white)))),
                ],
              ),
            ),
          ),
          Expanded(child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text("Minha Lista", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    IconButton(icon: const Icon(Icons.done_all, color: Colors.green), onPressed: _finishPurchase),
                  ]),
                  const Divider(),
                  Expanded(child: _items.isEmpty ? const Center(child: Text("Sua lista está vazia")) : ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        onTap: () => _editItem(index),
                        leading: Checkbox(value: item.isChecked, onChanged: (v) { setState(() => item.isChecked = v!); _saveData(); }),
                        title: Text(item.name, style: TextStyle(decoration: item.isChecked ? TextDecoration.lineThrough : null)),
                        subtitle: Text("${item.quantity}x € ${item.price.toStringAsFixed(2)}"),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text("€ ${(item.price * item.quantity).toStringAsFixed(2)}", style: const TextStyle(fontWeight: FontWeight.bold)),
                          IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () { setState(() => _items.removeAt(index)); _saveData(); }),
                        ]),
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
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white, 
        borderRadius: BorderRadius.circular(20), 
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05), // Corrigido aqui
            blurRadius: 8, 
            offset: const Offset(0, 4)
          )
        ]
      ),
      child: child,
    );
  }

  Widget _buildStyledField(String hint, TextEditingController controller, {bool isNumeric = true, Function(String)? onChanged}) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
    );
  }
}

// --- TELA DE HISTÓRICO ---
class HistoryScreen extends StatefulWidget {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Histórico"), centerTitle: true),
      body: _history.isEmpty ? const Center(child: Text("Nenhuma compra finalizada.")) : ListView.builder(
        itemCount: _history.length,
        itemBuilder: (context, index) {
          final session = _history[index];
          return Card(
            margin: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ExpansionTile(
              title: Text(session.marketName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(session.date)),
              trailing: Text("€ ${session.total.toStringAsFixed(2)}", style: const TextStyle(color: Color(0xFF2D5AF0), fontWeight: FontWeight.bold)),
              children: session.items.map((item) => ListTile(
                title: Text(item.name),
                trailing: Text("${item.quantity}x € ${item.price.toStringAsFixed(2)}"),
              )).toList(),
            ),
          );
        },
      ),
    );
  }
}