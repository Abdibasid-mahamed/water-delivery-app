class Product {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;
  final int? stock;
  final double? rating;
  final int? reviewCount;

  Product({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    this.stock,
    this.rating,
    this.reviewCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      imageUrl: json['image_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'image_url': imageUrl,
    };
  }
}
