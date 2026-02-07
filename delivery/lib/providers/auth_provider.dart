import 'package:flutter/material.dart';
import 'package:delivery/services/api_service.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  bool loading = false;
  User? _currentUser;
  String? _token;

  User? get currentUser => _currentUser;
  String? get token => _token;
  bool get isAdmin => _currentUser?.role == 'admin';

  String errorMessage = ''; 

  Future<bool> login(String email, String password) async {
    loading = true;
    notifyListeners();

    try {
      final res = await ApiService.post(
          'auth/login', {'email': email.trim(), 'password': password.trim()});

      if (res['status'] == 200 || res['status'] == 201) {
        final data = res['body']; 
        if (data != null && data['user'] != null) {
          _currentUser = User.fromJson(data['user']);
          _token = data['token'];
          notifyListeners();
        }
        loading = false;
        return true;
      } else {
        // Handle explicit error response or parsing error caught by ApiService
        if (res.containsKey('error')) {
            errorMessage = res['error'];
        } else if (res['body'] is Map && res['body'].containsKey('error')) {
          errorMessage = res['body']['error'];
        } else {
           errorMessage = "Login failed: Status ${res['status']}";
        }
        loading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("Error Login: $e");
      errorMessage = "Network Error: $e";
      loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String phone, String address) async {
    loading = true;
    notifyListeners();

    try {
      final res = await ApiService.post('auth/register', {
        'fullname': name.trim(), 
        'email': email.trim(),
        'password': password.trim(),
        'phone': phone.trim(), 
        'address': address.trim() 
      });

      debugPrint("Register Status: ${res['status']}");
      
      if (res['status'] == 201 || res['status'] == 200) {
        final data = res['body'];
        if (data != null && data['user'] != null) {
             _currentUser = User.fromJson(data['user']);
             _token = data['token'];
             notifyListeners();
        }
        loading = false;
        return true;
      }
      
      loading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint("Error Register: $e");
      loading = false;
      notifyListeners();
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    _token = null;
    notifyListeners();
  }

  void updateProfile(String name) {
    if (_currentUser != null) {
      _currentUser = User(
        id: _currentUser!.id,
        name: name,
        email: _currentUser!.email,
        phone: _currentUser!.phone,
        address: _currentUser!.address,
        role: _currentUser!.role,
        password: _currentUser!.password,
      );
      notifyListeners();
    }
  }

  Future<bool> updateUserProfile({
    required String name,
    required String phone,
    required String address,
    File? imageFile,
    }) async {
    loading = true;
    notifyListeners();

    try {
      // ApiService.baseUrl includes 'api/', so we append 'auth/profile'
      // But verify ApiService.baseUrl structure from previous view_file.
      // It is "http://localhost:5000/api/"
      final url = '${ApiService.baseUrl}auth/profile';
      var request = http.MultipartRequest('PUT', Uri.parse(url));

      // request.headers['Authorization'] = 'Bearer $_token'; // If needed in future

      if (_currentUser == null) {
          loading = false;
          notifyListeners();
          return false;
      }

      request.fields['id'] = _currentUser!.id;
      request.fields['fullname'] = name;
      request.fields['phone'] = phone;
      request.fields['address'] = address;

      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'profile_image',
          imageFile.path,
        ));
      }

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['user'] != null) {
          _currentUser = User.fromJson(data['user']);
          notifyListeners();
        }
        loading = false;
        return true;
      } else {
        errorMessage = "Update failed: ${response.statusCode}";
        debugPrint("Update Response: ${response.body}");
        loading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint("Update Profile Error: $e");
      errorMessage = "Error: $e";
      loading = false;
      notifyListeners();
      return false;
    }
  }

  void setCurrentUser(User user) {
    _currentUser = user;
    notifyListeners();
  }
}
