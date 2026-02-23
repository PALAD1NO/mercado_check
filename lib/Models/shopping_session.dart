import 'product.dart';

class ShoppingSession {
  String id;
  DateTime date;
  String marketName;
  List<Product> items;
  double total;

  ShoppingSession({
    required this.id,
    required this.date,
    required this.marketName,
    required this.items,
    required this.total,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'marketName': marketName,
        'items': items.map((i) => i.toJson()).toList(),
        'total': total,
      };

  factory ShoppingSession.fromJson(Map<String, dynamic> json) =>
      ShoppingSession(
        id: json['id'],
        date: DateTime.parse(json['date']),
        marketName: json['marketName'],
        items:
            (json['items'] as List).map((i) => Product.fromJson(i)).toList(),
        total: json['total'],
      );
}