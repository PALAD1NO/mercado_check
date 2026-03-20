import 'dart:convert';

class ShoppingItem {
  const ShoppingItem({
    required this.name,
    required this.quantity,
    required this.price,
    required this.category,
    this.isPurchased = false,
  });

  final String name;
  final int quantity;
  final double price;
  final String category;
  final bool isPurchased;

  ShoppingItem copyWith({
    String? name,
    int? quantity,
    double? price,
    String? category,
    bool? isPurchased,
  }) {
    return ShoppingItem(
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      category: category ?? this.category,
      isPurchased: isPurchased ?? this.isPurchased,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
      'category': category,
      'isPurchased': isPurchased,
    };
  }

  factory ShoppingItem.fromMap(Map<String, dynamic> map) {
    return ShoppingItem(
      name: map['name'] as String? ?? '',
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      category: map['category'] as String? ?? 'outros',
      isPurchased: map['isPurchased'] as bool? ?? false,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory ShoppingItem.fromJson(String source) {
    return ShoppingItem.fromMap(jsonDecode(source) as Map<String, dynamic>);
  }
}
