class AnalyticsModel {
  final double totalRevenue;
  final int totalOrders;
  final int pendingOrders;
  final int deliveredOrders;
  final int totalUsers;
  final List<PopularProduct> popularProducts;
  final List<DailyOrder> recentOrders;

  AnalyticsModel({
    required this.totalRevenue,
    required this.totalOrders,
    required this.pendingOrders,
    required this.deliveredOrders,
    required this.totalUsers,
    required this.popularProducts,
    required this.recentOrders,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> json) {
    int pending = 0;
    int delivered = 0;
    
    if (json['orderStats'] != null) {
      for (var stat in json['orderStats']) {
        if (stat['status'] == 'Pending') {
          pending = int.parse(stat['count'].toString());
        } else if (stat['status'] == 'Delivered') {
          delivered = int.parse(stat['count'].toString());
        }
      }
    }

    return AnalyticsModel(
      totalRevenue: double.parse(json['totalRevenue'].toString()),
      totalOrders: pending + delivered,
      pendingOrders: pending,
      deliveredOrders: delivered,
      totalUsers: int.parse(json['totalUsers'].toString()),
      popularProducts: (json['popularProducts'] as List?)
              ?.map((p) => PopularProduct.fromJson(p))
              .toList() ??
          [],
      recentOrders: (json['recentOrders'] as List?)
              ?.map((o) => DailyOrder.fromJson(o))
              .toList() ??
          [],
    );
  }
}

class PopularProduct {
  final String id;
  final String name;
  final double price;
  final String? imageUrl;
  final int orderCount;
  final int totalQuantity;
  final double totalRevenue;

  PopularProduct({
    required this.id,
    required this.name,
    required this.price,
    this.imageUrl,
    required this.orderCount,
    required this.totalQuantity,
    required this.totalRevenue,
  });

  factory PopularProduct.fromJson(Map<String, dynamic> json) {
    return PopularProduct(
      id: json['id'].toString(),
      name: json['name'] ?? 'Unknown',
      price: double.parse(json['price'].toString()),
      imageUrl: json['image_url'],
      orderCount: int.parse(json['order_count'].toString()),
      totalQuantity: int.parse(json['total_quantity'].toString()),
      totalRevenue: double.parse(json['total_revenue'].toString()),
    );
  }
}

class DailyOrder {
  final DateTime date;
  final int count;

  DailyOrder({
    required this.date,
    required this.count,
  });

  factory DailyOrder.fromJson(Map<String, dynamic> json) {
    return DailyOrder(
      date: DateTime.parse(json['date']),
      count: int.parse(json['count'].toString()),
    );
  }
}
