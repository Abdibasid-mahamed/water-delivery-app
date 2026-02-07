class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final String productId;
  final String productName;
  final double productPrice;
  final String? productImage;
  final int quantity;
  final double totalPrice;
  final String status;
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.productId,
    required this.productName,
    required this.productPrice,
    this.productImage,
    required this.quantity,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      userName: json['user_name'] ?? 'Unknown',
      userEmail: json['user_email'] ?? '',
      userPhone: json['user_phone'] ?? '',
      productId: json['product_id'].toString(),
      productName: json['product_name'] ?? 'Unknown Product',
      productPrice: double.parse(json['product_price'].toString()),
      productImage: json['product_image'],
      quantity: int.parse(json['quantity'].toString()),
      totalPrice: double.parse(json['total_price'].toString()),
      status: json['status'] ?? 'Pending',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
