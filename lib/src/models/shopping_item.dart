import 'dart:convert';

class ShoppingItem {
  const ShoppingItem({
    required this.name,
    required this.quantity,
    required this.price,
    required this.category,
  });

  final String name;
  final int quantity;
  final double price;
  final String category;

  ShoppingItem copyWith({
    String? name,
    int? quantity,
    double? price,
    String? category,
  }) {
    return ShoppingItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      category: category ?? this.category,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      'category': category,
    };
  }

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      name: map['name'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      category: map['category'] as String? ?? 'outros',
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ShoppingItem.fromJson(String source) {
    return ShoppingItem.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}
