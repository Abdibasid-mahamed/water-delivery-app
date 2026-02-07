import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../models/admin/admin_user_model.dart';
import '../../services/admin/admin_api_service.dart';

class AdminAuthProvider extends ChangeNotifier {
  bool _loading = false;
  AdminUser? _currentAdmin;
  String _errorMessage = '';

  bool get loading => _loading;
  AdminUser? get currentAdmin => _currentAdmin;
  String get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentAdmin != null;

  Future<bool> login(String email, String password) async {
    _loading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final res = await AdminApiService.post(
        'auth/login',
        {'email': email.trim(), 'password': password.trim()},
      );

      debugPrint("Admin Login Status: ${res['status']}");

      if (res['status'] == 200 || res['status'] == 201) {
        final data = res['body'];
        
        if (data != null && data['user'] != null) {
          // Check if user has admin role
          if (data['user']['role'] != 'admin') {
            _errorMessage = 'Access denied. Admin privileges required.';
            _loading = false;
            notifyListeners();
            return false;
          }

          _currentAdmin = AdminUser.fromJson({
            ...data['user'],
            'token': data['token'],
          });

          // Set token for future API calls
          AdminApiService.setToken(data['token']);

          // Save to SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('admin_token', data['token']);
          await prefs.setString('admin_user', jsonEncode(data['user']));

          _loading = false;
          notifyListeners();
          return true;
        }
      }

      _errorMessage = res['body']?['error'] ?? 'Login failed';
      _loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint("Admin Login Error: $e");
      _errorMessage = "Network Error: $e";
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> tryAutoLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!prefs.containsKey('admin_token')) return false;

      final token = prefs.getString('admin_token');
      final userDataStr = prefs.getString('admin_user');

      if (token != null && userDataStr != null) {
        final userData = jsonDecode(userDataStr);
        _currentAdmin = AdminUser.fromJson({
          ...userData,
          'token': token,
        });
        AdminApiService.setToken(token);
        notifyListeners();
        return true;
      }
    } catch (e) {
      debugPrint("Auto Login Error: $e");
    }
    return false;
  }

  Future<void> setAdminSessionFromUser(Map<String, dynamic> userData, String token) async {
    _currentAdmin = AdminUser.fromJson({
      ...userData,
      'token': token,
    });
    AdminApiService.setToken(token);
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('admin_token', token);
    await prefs.setString('admin_user', jsonEncode(userData));
    
    notifyListeners();
  }

  Future<void> logout() async {
    _currentAdmin = null;
    AdminApiService.clearToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('admin_token');
    await prefs.remove('admin_user');
    notifyListeners();
  }
}
