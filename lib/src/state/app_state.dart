import 'package:flutter/foundation.dart';

import '../data/app_storage.dart';
import '../models/country_option.dart';
import '../models/shopping_item.dart';
import '../models/shopping_session.dart';

enum AppThemePreference { light, dark }

class AppState extends ChangeNotifier {
  AppState({AppStorage? storage}) : _storage = storage ?? AppStorage();

  final AppStorage _storage;

  bool _isInitialized = false;
  List<ShoppingItem> _items = [];
  List<ShoppingSession> _sessions = [];
  double _limit = 0;
  int _selectedTabIndex = 0;
  CountryOption _country = countryOptions.first;
  AppThemePreference _themePreference = AppThemePreference.light;

  bool get isInitialized => _isInitialized;
  List<ShoppingItem> get items => List.unmodifiable(_items);
  List<ShoppingSession> get sessions =>
      List.unmodifiable([..._sessions]..sort((a, b) => b.date.compareTo(a.date)));
  double get limit => _limit;
  int get selectedTabIndex => _selectedTabIndex;
  CountryOption get country => _country;
  AppThemePreference get themePreference => _themePreference;
  String get currencySymbol => _country.symbol;
  double get total =>
      _items.fold(0, (sum, item) => sum + (item.price * item.quantity));
  double get remaining => _limit > 0 ? _limit - total : 0;

  Future<void> initialize() async {
    _items = await _storage.loadItems();
    _limit = await _storage.loadLimit();
    _country = countryByCode(await _storage.loadCountryCode());
    _sessions = await _storage.loadSessions();
    _themePreference = _themeFromString(await _storage.loadThemeMode());
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> addItem(ShoppingItem item) async {
    _items = [..._items, item];
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> updateItem(int index, ShoppingItem item) async {
    _items = [
      for (var i = 0; i < _items.length; i++) i == index ? item : _items[i],
    ];
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> removeItem(int index) async {
    _items = [
      for (var i = 0; i < _items.length; i++)
        if (i != index) _items[i],
    ];
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> clearItems() async {
    _items = [];
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> setAllItemQuantitiesToOne() async {
    _items = _items
        .map((item) => item.copyWith(quantity: 1))
        .toList(growable: false);
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> toggleItemPurchased(int index) async {
    _items = [
      for (var i = 0; i < _items.length; i++)
        i == index
            ? _items[i].copyWith(isPurchased: !_items[i].isPurchased)
            : _items[i],
    ];
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> setLimit(double value) async {
    _limit = value;
    await _storage.saveLimit(_limit);
    notifyListeners();
  }

  Future<void> setCountry(String code) async {
    _country = countryByCode(code);
    await _storage.saveCountryCode(code);
    notifyListeners();
  }

  Future<void> setThemePreference(AppThemePreference preference) async {
    if (_themePreference == preference) return;
    _themePreference = preference;
    await _storage.saveThemeMode(_themeToString(preference));
    notifyListeners();
  }

  void setSelectedTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  Future<void> finishPurchase(String marketName) async {
    final session = ShoppingSession(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      marketName: marketName,
      date: DateTime.now(),
      total: total,
      items: _items,
    );
    _sessions = [session, ..._sessions];
    _items = [];
    await _storage.saveSessions(_sessions);
    await _storage.saveItems(_items);
    notifyListeners();
  }

  Future<void> deleteSession(String sessionId) async {
    _sessions = _sessions.where((session) => session.id != sessionId).toList();
    await _storage.saveSessions(_sessions);
    notifyListeners();
  }

  Future<void> reuseSession(ShoppingSession session) async {
    _items = [
      ..._items,
      ...session.items.map(
        (item) => item.copyWith(price: 0, isPurchased: false),
      ),
    ];
    await _storage.saveItems(_items);
    notifyListeners();
  }

  String? comparePrice(String name, double price) {
    if (name.trim().isEmpty || price <= 0) return null;

    final normalizedName = name.trim().toLowerCase();
    final historyPrices = <double>[];

    for (final session in _sessions) {
      for (final item in session.items) {
        if (item.name.trim().toLowerCase() == normalizedName && item.price > 0) {
          historyPrices.add(item.price);
        }
      }
    }

    if (historyPrices.isEmpty) return null;

    final average =
        historyPrices.reduce((sum, value) => sum + value) / historyPrices.length;
    final difference = price - average;

    if (difference.abs() < 0.001) return 'equal';
    return difference < 0 ? 'lower' : 'higher';
  }

  AppThemePreference _themeFromString(String value) {
    switch (value) {
      case 'dark':
        return AppThemePreference.dark;
      default:
        return AppThemePreference.light;
    }
  }

  String _themeToString(AppThemePreference value) {
    switch (value) {
      case AppThemePreference.dark:
        return 'dark';
      case AppThemePreference.light:
        return 'light';
    }
  }
}
