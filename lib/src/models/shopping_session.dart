import 'dart:convert';

import 'shopping_item.dart';

class ShoppingSession {
  const ShoppingSession({
    required this.id,
    required this.marketName,
    required this.date,
    required this.total,
    required this.items,
  });

  final String id;
  final String marketName;
  final DateTime date;
  final double total;
  final List<ShoppingItem> items;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'marketName': marketName,
      'date': date.toIso8601String(),
      'total': total,
      'items': items.map((item) => item.toMap()).toList(),
    };
  }

  factory ShoppingSession.fromMap(Map<String, dynamic> map) {
    return ShoppingSession(
      id: map['id'] as String? ?? '',
      marketName: map['marketName'] as String? ?? '',
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      total: (map['total'] as num?)?.toDouble() ?? 0,
      items: ((map['items'] as List<dynamic>?) ?? [])
          .map((item) => ShoppingItem.fromMap(item as Map<String, dynamic>))
          .toList(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ShoppingSession.fromJson(String source) {
    return ShoppingSession.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}
