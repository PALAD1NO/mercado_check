import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/shopping_item.dart';
import '../models/shopping_session.dart';

class AppStorage {
  static const _itemsKey = 'mercado_check_items';
  static const _limitKey = 'mercado_check_limit';
  static const _countryKey = 'mercado_check_country';
  static const _sessionsKey = 'mercado_check_sessions';
  static const _themeModeKey = 'mercado_check_theme_mode';

  Future<SharedPreferences> get _prefs async => SharedPreferences.getInstance();

  Future<List<ShoppingItem>> loadItems() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_itemsKey);
    if (raw == null || raw.isEmpty) return [];
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((item) => ShoppingItem.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveItems(List<ShoppingItem> items) async {
    final prefs = await _prefs;
    final data = items.map((item) => item.toMap()).toList();
    await prefs.setString(_itemsKey, jsonEncode(data));
  }

  Future<double> loadLimit() async {
    final prefs = await _prefs;
    return prefs.getDouble(_limitKey) ?? 0;
  }

  Future<void> saveLimit(double limit) async {
    final prefs = await _prefs;
    await prefs.setDouble(_limitKey, limit);
  }

  Future<String> loadCountryCode() async {
    final prefs = await _prefs;
    return prefs.getString(_countryKey) ?? 'PT';
  }

  Future<void> saveCountryCode(String code) async {
    final prefs = await _prefs;
    await prefs.setString(_countryKey, code);
  }

  Future<List<ShoppingSession>> loadSessions() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_sessionsKey);
    if (raw == null || raw.isEmpty) return [];
    final data = jsonDecode(raw) as List<dynamic>;
    return data
        .map((item) => ShoppingSession.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSessions(List<ShoppingSession> sessions) async {
    final prefs = await _prefs;
    final data = sessions.map((session) => session.toMap()).toList();
    await prefs.setString(_sessionsKey, jsonEncode(data));
  }

  Future<String> loadThemeMode() async {
    final prefs = await _prefs;
    return prefs.getString(_themeModeKey) ?? 'light';
  }

  Future<void> saveThemeMode(String mode) async {
    final prefs = await _prefs;
    await prefs.setString(_themeModeKey, mode);
  }
}
