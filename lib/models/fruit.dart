class Fruit {
  final int id;
  final String name;
  double price;
  final String imageUrl;
  final String category;
  final String barcode;
  double stockQuantity;
  bool inStock;

  Fruit({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.category,
    required this.barcode,
    required this.stockQuantity,
    this.inStock = true,
  });

  factory Fruit.fromJson(Map<String, dynamic> json) {
    return Fruit(
      id: json['id'] as int,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: json['imageUrl'] as String,
      category: json['category'] as String? ?? 'Прочее',
      barcode: json['barcode'] as String? ?? '',
      stockQuantity: (json['stockQuantity'] as num?)?.toDouble() ?? 50.0,
      inStock: json['inStock'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'category': category,
      'barcode': barcode,
      'stockQuantity': stockQuantity,
      'inStock': inStock,
    };
  }
}
