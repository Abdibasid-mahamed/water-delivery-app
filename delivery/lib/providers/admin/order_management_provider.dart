import 'package:flutter/material.dart';
import '../../models/admin/order_model.dart';
import '../../services/admin/admin_api_service.dart';

class OrderManagementProvider extends ChangeNotifier {
  bool _loading = false;
  List<OrderModel> _orders = [];
  String _errorMessage = '';

  bool get loading => _loading;
  List<OrderModel> get orders => _orders;
  String get errorMessage => _errorMessage;

  Future<void> fetchOrders({String? status, String? startDate, String? endDate, String? userId, String? token}) async {
    _loading = true;
    notifyListeners();

    try {
      Map<String, String> queryParams = {};
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (startDate != null) queryParams['startDate'] = startDate;
      if (endDate != null) queryParams['endDate'] = endDate;
      if (userId != null) queryParams['userId'] = userId;

      final res = await AdminApiService.get('admin/orders', queryParams: queryParams, token: token);

      if (res['status'] == 200) {
        final data = res['body'];
        if (data is List) {
          _orders = data.map((order) => OrderModel.fromJson(order)).toList();
        }
      } else {
        _errorMessage = res['body']?['error'] ?? 'Failed to fetch orders';
      }

      _loading = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Fetch Orders Error: $e");
      _errorMessage = "Error: $e";
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateOrderStatus(String orderId, String newStatus, {String? token}) async {
    try {
      final res = await AdminApiService.put(
        'admin/orders/$orderId/status',
        {'status': newStatus},
        token: token,
      );

      if (res['status'] == 200) {
        // Update local order status
        final index = _orders.indexWhere((order) => order.id == orderId);
        if (index != -1) {
          // Refresh orders to get updated data
          await fetchOrders(token: token);
        }
        return true;
      } else {
        _errorMessage = res['body']?['error'] ?? 'Failed to update status';
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("Update Order Status Error: $e");
      _errorMessage = "Error: $e";
      notifyListeners();
      return false;
    }
  }

  List<OrderModel> getOrdersByStatus(String status) {
    if (status == 'All') return _orders;
    return _orders.where((order) => order.status == status).toList();
  }
}
