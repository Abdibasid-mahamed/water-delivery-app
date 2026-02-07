import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../../models/admin/product_model.dart';
import '../../services/admin/admin_api_service.dart';

class AdminProductManagementProvider extends ChangeNotifier {
  bool _loading = false;
  List<ProductModel> _products = [];
  String _errorMessage = '';

  bool get loading => _loading;
  List<ProductModel> get products => _products;
  String get errorMessage => _errorMessage;

  Future<void> fetchProducts({String? token}) async {
    _loading = true;
    notifyListeners();

    try {
      final res = await AdminApiService.get('products', token: token);

      if (res['status'] == 200) {
        final List<dynamic> data;
        if (res['body'] is List) {
          data = res['body'];
        } else if (res['body'] is Map && res['body']['data'] is List) {
          data = res['body']['data'];
        } else {
          data = [];
        }

        _products = data.map((product) => ProductModel.fromJson(product)).toList();
        _errorMessage = '';
      } else {
        _errorMessage = (res['body'] is Map ? res['body']['error'] : null) ?? 'Failed to fetch products';
      }

      _loading = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Fetch Products Error: $e");
      _errorMessage = "Error: $e";
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(String name, double price, String? imageUrl, {String? imagePath, Uint8List? imageBytes, String? fileName, String? token}) async {
    try {
      final Map<String, dynamic> res;
      if (imagePath != null || imageBytes != null) {
        res = await AdminApiService.multipart(
          'POST',
          'admin/products',
          {'name': name, 'price': price.toString()},
          fileKey: 'image',
          filePath: imagePath,
          fileBytes: imageBytes,
          fileName: fileName,
          token: token,
        );
      } else {
        res = await AdminApiService.post('admin/products', {
          'name': name,
          'price': price,
          'image_url': imageUrl,
        }, token: token);
      }

      if (res['status'] == 201 || res['status'] == 200) {
        await fetchProducts(token: token); // Refresh product list
        return true;
      } else {
        // Extract error message properly
        String errorMsg = 'Failed to add product';
        if (res['body'] != null && res['body'] is Map) {
          errorMsg = (res['body']['error'] ?? res['body']['message'] ?? errorMsg).toString();
        } else if (res['body'] is String && res['body'].toString().isNotEmpty) {
          errorMsg = res['body'].toString();
        }
        _errorMessage = errorMsg;
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("Add Product Error: $e");
      _errorMessage = "Connection Error: $e";
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(String productId, String name, double price, String? imageUrl, {String? imagePath, Uint8List? imageBytes, String? fileName, String? token}) async {
    try {
      final Map<String, dynamic> res;
      if (imagePath != null || imageBytes != null) {
        res = await AdminApiService.multipart(
          'PUT',
          'admin/products/$productId',
          {'name': name, 'price': price.toString()},
          fileKey: 'image',
          filePath: imagePath,
          fileBytes: imageBytes,
          fileName: fileName,
          token: token,
        );
      } else {
        res = await AdminApiService.put('admin/products/$productId', {
          'name': name,
          'price': price,
          'image_url': imageUrl,
        }, token: token);
      }

      if (res['status'] == 200) {
        await fetchProducts(token: token); // Refresh product list
        return true;
      } else {
        if (res['body'] != null && res['body'] is Map) {
          _errorMessage = (res['body']['error'] ?? res['body']['message'] ?? 'Failed to update product').toString();
        } else {
          _errorMessage = 'Failed to update product';
        }
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("Update Product Error: $e");
      _errorMessage = "Error: $e";
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(String productId, {String? token}) async {
    try {
      final res = await AdminApiService.delete('admin/products/$productId', token: token);

      if (res['status'] == 200) {
        await fetchProducts(token: token); // Refresh product list
        return true;
      } else {
        _errorMessage = res['body']?['error'] ?? 'Failed to delete product';
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("Delete Product Error: $e");
      _errorMessage = "Error: $e";
      notifyListeners();
      return false;
    }
  }
}
