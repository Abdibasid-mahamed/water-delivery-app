import 'package:flutter/material.dart';
import 'dart:typed_data';
import '../models/product_model.dart';
import '../services/api_service.dart';

class ProductManagementProvider extends ChangeNotifier {
  List<Product> _products = [];
  bool _loading = false;
  String? _error;

  List<Product> get products => _products;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchProducts() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.get('products');
      if (res['status'] == 200) {
        final List<dynamic> data = res['body'] is List ? res['body'] : (res['body']['data'] ?? []);
        _products = data.map((p) => Product.fromJson(p)).toList();
      } else {
        _error = res['body']['message'] ?? 'Failed to fetch products';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addProduct(Product product, String token, {String? imagePath, Uint8List? imageBytes, String? fileName}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final Map<String, dynamic> res;
      if (imagePath != null || imageBytes != null) {
        res = await ApiService.multipart(
          'POST',
          'admin/products',
          {'name': product.name, 'price': product.price.toString()},
          fileKey: 'image',
          filePath: imagePath,
          fileBytes: imageBytes,
          fileName: fileName,
          token: token,
        );
      } else {
        res = await ApiService.post('admin/products', product.toJson(), token: token);
      }

      if (res['status'] == 201 || res['status'] == 200) {
        await fetchProducts();
        return true;
      } else {
        _error = (res['body'] is Map ? res['body']['error'] : null) ?? 'Failed to add product';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> updateProduct(String id, Product product, String token, {String? imagePath, Uint8List? imageBytes, String? fileName}) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final Map<String, dynamic> res;
      if (imagePath != null || imageBytes != null) {
        res = await ApiService.multipart(
          'PUT',
          'admin/products/$id',
          {'name': product.name, 'price': product.price.toString()},
          fileKey: 'image',
          filePath: imagePath,
          fileBytes: imageBytes,
          fileName: fileName,
          token: token,
        );
      } else {
        res = await ApiService.put('admin/products/$id', product.toJson(), token: token);
      }

      if (res['status'] == 200) {
        await fetchProducts();
        return true;
      } else {
        _error = (res['body'] is Map ? res['body']['error'] : null) ?? 'Failed to update product';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteProduct(String id, String token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.delete('admin/products/$id', token: token);
      if (res['status'] == 200) {
        _products.removeWhere((p) => p.id == id);
        return true;
      } else {
        _error = res['body']['error'] ?? 'Failed to delete product';
        return false;
      }
    } catch (e) {
      _error = e.toString();
      return false;
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
