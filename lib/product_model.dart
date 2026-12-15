
class Product {
  final int id;
  final String name;
  final String description;
  final int price;
  final int stock;
  final int categoryId;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.categoryId,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String,
      price: map['price'] as int,
      stock: map['stock'] as int,
      categoryId: map['category_id'] as int,
    );
  }
}
