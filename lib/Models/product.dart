class Product {
  String name;
  int quantity;
  double price;
  bool isChecked;

  Product({
    required this.name,
    required this.quantity,
    required this.price,
    this.isChecked = false,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'quantity': quantity,
        'price': price,
        'isChecked': isChecked,
      };

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        name: json['name'],
        quantity: json['quantity'],
        price: json['price'],
        isChecked: json['isChecked'] ?? false,
      );
}