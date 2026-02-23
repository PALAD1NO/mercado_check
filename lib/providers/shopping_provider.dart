import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/product.dart';
import '../models/shopping_session.dart';

class ShoppingProvider extends ChangeNotifier {
  List<Product> items = [];
  List<ShoppingSession> history = [];
  double limit = 50.0;

  ShoppingProvider() {
    loadData();
  }

  double get total =>
      items.fold(0, (sum, item) => sum + item.price * item.quantity);

  double get remaining => limit - total;

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    final savedItems = prefs.getString('shopping_list');
    final savedHistory = prefs.getString('shopping_history');
    final savedLimit = prefs.getString('limit_value');

    if (savedItems != null) {
      items = (json.decode(savedItems) as List)
          .map((i) => Product.fromJson(i))
          .toList();
    }

    if (savedHistory != null) {
      history = (json.decode(savedHistory) as List)
          .map((h) => ShoppingSession.fromJson(h))
          .toList();
    }

    if (savedLimit != null) {
      limit = double.tryParse(savedLimit) ?? 50.0;
    }

    notifyListeners();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
        'shopping_list', json.encode(items.map((i) => i.toJson()).toList()));

    await prefs.setString(
        'shopping_history', json.encode(history.map((h) => h.toJson()).toList()));

    await prefs.setString('limit_value', limit.toString());
  }

  void addItem(Product product) {
    items.add(product);
    saveData();
    notifyListeners();
  }

  void updateItem(int index, Product product) {
    items[index] = product;
    saveData();
    notifyListeners();
  }

  void removeItem(int index) {
    items.removeAt(index);
    saveData();
    notifyListeners();
  }

  void clearAll() {
    items.clear();
    saveData();
    notifyListeners();
  }

  void resetPrices() {
    for (var item in items) {
      item.price = 0;
    }
    saveData();
    notifyListeners();
  }

  void resetQuantities() {
    for (var item in items) {
      item.quantity = 1;
    }
    saveData();
    notifyListeners();
  }

  void reuseList(ShoppingSession session) {
    items = session.items
        .map((i) => Product(
              name: i.name,
              quantity: i.quantity,
              price: i.price,
              isChecked: false,
            ))
        .toList();

    saveData();
    notifyListeners();
  }

  void finishPurchase(String marketName) {
    history.add(ShoppingSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      marketName: marketName.isEmpty ? "Mercado Geral" : marketName,
      items: List.from(items),
      total: total,
    ));

    items.clear();
    saveData();
    notifyListeners();
  }

  void setLimit(double value) {
    limit = value;
    saveData();
    notifyListeners();
  }
}