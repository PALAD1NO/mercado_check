import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/src/data/app_storage.dart';
import 'package:flutter_app/src/models/shopping_item.dart';
import 'package:flutter_app/src/models/shopping_session.dart';
import 'package:flutter_app/src/state/app_state.dart';

class _FakeStorage extends AppStorage {
  List<ShoppingItem> storedItems = [];
  List<ShoppingSession> storedSessions = [];
  double storedLimit = 0;
  String storedCountryCode = 'PT';

  @override
  Future<List<ShoppingItem>> loadItems() async => storedItems;

  @override
  Future<void> saveItems(List<ShoppingItem> items) async {
    storedItems = List<ShoppingItem>.from(items);
  }

  @override
  Future<double> loadLimit() async => storedLimit;

  @override
  Future<void> saveLimit(double limit) async {
    storedLimit = limit;
  }

  @override
  Future<String> loadCountryCode() async => storedCountryCode;

  @override
  Future<void> saveCountryCode(String code) async {
    storedCountryCode = code;
  }

  @override
  Future<List<ShoppingSession>> loadSessions() async => storedSessions;

  @override
  Future<void> saveSessions(List<ShoppingSession> sessions) async {
    storedSessions = List<ShoppingSession>.from(sessions);
  }
}

void main() {
  test('AppState finaliza compra e guarda historico', () async {
    final storage = _FakeStorage();
    final appState = AppState(storage: storage);

    await appState.initialize();
    await appState.addItem(
      const ShoppingItem(
        name: 'Leite',
        quantity: 2,
        price: 1.5,
        category: 'laticinios',
      ),
    );
    await appState.finishPurchase('Mercado Central');

    expect(appState.items, isEmpty);
    expect(appState.sessions, hasLength(1));
    expect(appState.sessions.first.marketName, 'Mercado Central');
    expect(appState.sessions.first.total, 3.0);
  });
}
