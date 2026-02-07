import 'package:flutter/material.dart';
import '../../models/admin/user_model.dart';
import '../../services/admin/admin_api_service.dart';

class AdminUserManagementProvider extends ChangeNotifier {
  bool _loading = false;
  List<UserModel> _users = [];
  String _errorMessage = '';

  bool get loading => _loading;
  List<UserModel> get users => _users;
  String get errorMessage => _errorMessage;

  Future<void> fetchUsers({String? token}) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final res = await AdminApiService.get('admin/users', token: token);

      if (res['status'] == 200) {
        final body = res['body'];
        final List<dynamic> data;
        
        if (body is Map && body.containsKey('data') && body['data'] is List) {
          data = body['data'];
        } else if (body is List) {
          data = body;
        } else {
          data = [];
        }

        _users = data.map((user) => UserModel.fromJson(user)).toList();
      } else {
        _errorMessage = (res['body'] is Map ? res['body']['error'] : null) ?? 'Failed to fetch users';
      }

      _loading = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Fetch Users Error: $e");
      _errorMessage = "Error: $e";
      _loading = false;
      notifyListeners();
    }
  }

  List<UserModel> searchUsers(String query) {
    if (query.isEmpty) return _users;
    
    return _users.where((user) {
      return user.fullname.toLowerCase().contains(query.toLowerCase()) ||
          user.email.toLowerCase().contains(query.toLowerCase());
    }).toList();
  }

  Future<bool> deleteUser(String userId, {String? token}) async {
    try {
      final res = await AdminApiService.delete('admin/users/$userId', token: token);
      if (res['status'] == 200) {
        _users.removeWhere((user) => user.id == userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = (res['body'] is Map ? res['body']['error'] : null) ?? 'Failed to delete user';
        return false;
      }
    } catch (e) {
      _errorMessage = "Error deleting user: $e";
      return false;
    }
  }
}
