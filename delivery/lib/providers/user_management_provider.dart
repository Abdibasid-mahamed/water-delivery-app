import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class UserManagementProvider extends ChangeNotifier {
  List<User> _users = [];
  bool _loading = false;
  String? _error;

  List<User> get users => _users;
  bool get loading => _loading;
  String? get error => _error;

  Future<void> fetchUsers(String token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.get('admin/users', token: token);
      if (res['status'] == 200) {
        final dynamic body = res['body'];
        final List<dynamic> data = (body is Map && body.containsKey('data')) 
            ? body['data'] 
            : (body is List ? body : []);
        _users = data.map((u) => User.fromJson(u)).toList();
      } else {
        _error = res['body']['message'] ?? 'Failed to fetch users';
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<bool> addUser(User user, String token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.post('auth/register', user.toJson(), token: token);
      if (res['status'] == 201 || res['status'] == 200) {
        await fetchUsers(token);
        return true;
      } else {
        _error = res['body']['message'] ?? 'Failed to add user';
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

  Future<bool> deleteUser(String userId, String token) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.delete('admin/users/$userId', token: token);
      if (res['status'] == 200) {
        _users.removeWhere((u) => u.id == userId);
        return true;
      } else {
        _error = res['body']['message'] ?? 'Failed to delete user';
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
