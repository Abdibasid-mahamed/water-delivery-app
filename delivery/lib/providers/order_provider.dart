import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../models/product_model.dart';
import '../models/products_data.dart';
import '../services/api_service.dart';


class OrderProvider with ChangeNotifier {
  final List<OrderItemModel> _orders = []; // Current cart items
  final List<List<OrderItemModel>> _orderHistory = []; // Past placed orders
  List<Product> _products = [];
  bool _loading = false;
  String? _userId;
  String _errorMessage = '';

  bool get loading => _loading;
  String? get userId => _userId;
  String get errorMessage => _errorMessage;

  OrderProvider() {
    fetchProducts(); // Try to fetch from backend
  }

  List<OrderItemModel> get orders => _orders;
  List<List<OrderItemModel>> get orderHistory => _orderHistory;
  List<Product> get products => _products;

  // --- Clear data on logout ---
  void clearData() {
    _orders.clear();
    _orderHistory.clear();
    _userId = null;
    _errorMessage = '';
    notifyListeners();
  }

  // --- Set User ID and fetch history ---
  void setUserId(String id) {
    _userId = id;
    fetchOrderHistory();
  }

  // --- Xisaabi total amount ---
  double get totalAmount {
    double total = 0.0;
    for (var item in _orders) {
      total += item.price * item.quantity;
    }
    return total;
  }

  // --- Fetch products from backend ---
  Future<void> fetchProducts() async {
    // Always start with hardcoded products to ensure the list isn't empty
    _loadHardcodedProducts();

    try {
      final response = await ApiService.get('products');
      if (response['status'] == 200) {
        final List<dynamic> productData = response['body'] is List ? response['body'] : (response['body']['data'] ?? []);
        if (productData.isNotEmpty) {
          final dbProducts = productData.map((json) => Product.fromJson(json)).toList();
          
          // Merge database products with existing ones (avoid duplicates by ID)
          for (var dbProduct in dbProducts) {
            final index = _products.indexWhere((p) => p.id == dbProduct.id);
            if (index != -1) {
              _products[index] = dbProduct; // Update existing
            } else {
              _products.add(dbProduct); // Add new
            }
          }
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error fetching products from backend: $e');
    }
  }

  // --- Load hardcoded products as fallback ---
  void _loadHardcodedProducts() {
    _products = List.from(allProducts);
    notifyListeners();
    print('Loaded \${_products.length} hardcoded products as fallback');
  }

  // --- Function-ka kordhinta (increaseQuantity) ---
  void increaseQuantity(String id) {
    final index = _orders.indexWhere((item) => item.id == id);
    if (index != -1) {
      _orders[index].quantity++;
      notifyListeners();
    }
  }

  // --- Function-ka dhimista (decreaseQuantity) ---
  void decreaseQuantity(String id) {
    final index = _orders.indexWhere((item) => item.id == id);
    if (index != -1) {
      if (_orders[index].quantity > 1) {
        _orders[index].quantity--;
      } else {
        _orders.removeAt(index);
      }
      notifyListeners();
    }
  }

  // --- Add product to cart ---
  void addOrder(OrderItemModel item) {
    final index = _orders.indexWhere((order) => order.id == item.id);
    if (index != -1) {
      _orders[index].quantity++;
    } else {
      _orders.add(item);
    }
    notifyListeners();
  }

  // --- Place order to backend ---
  Future<bool> placeOrder(BuildContext context) async {
    try {
      if (_orders.isEmpty) {
        return false;
      }
      _loading = true;
      notifyListeners();

      // Actually send to backend if we have a userId
      if (_userId != null) {
        for (var item in _orders) {
          await ApiService.post('orders', {
            'user_id': _userId,
            'product_id': item.id,
            'quantity': item.quantity,
            'total_price': item.price * item.quantity,
          });
        }
      }

      _orderHistory.add(List.from(_orders));
      _orders.clear();
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _loading = false;
      notifyListeners();
      print('Error placing order: $e');
      return false;
    }
  }

  // --- Fetch order history from backend ---
  Future<void> fetchOrderHistory() async {
    if (_userId == null) {
      _errorMessage = 'User not logged in';
      notifyListeners();
      return;
    }
    
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final response = await ApiService.get('orders/$_userId');
      if (response['status'] == 200) {
        dynamic body = response['body'];
        // ApiService wraps lists in {'data': list}, so unpack it if needed
        if (body is Map && body.containsKey('data')) {
            body = body['data'];
        }
        
        final List<dynamic> data = body is List ? body : [];
        
        _orderHistory.clear();
        for (var row in data) {
          _orderHistory.add([
            OrderItemModel(
              id: row['product_id'].toString(),
              name: row['product_name'] ?? 'Product',
              image: row['image'] ?? '',
              price: double.parse(row['total_price'].toString()) / int.parse(row['quantity'].toString()),
              quantity: int.parse(row['quantity'].toString()),
            )
          ]);
        }
        notifyListeners();
      } else {
        _errorMessage = 'Failed to load orders: ${response['status']}';
      }
    } catch (e) {
      print('Error fetching order history: $e');
      _errorMessage = 'Error: $e';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
