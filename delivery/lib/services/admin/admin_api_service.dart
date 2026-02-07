import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';

class AdminApiService {
  static String get hostUrl {
    if (kIsWeb) return "http://localhost:5000/";
    try {
      if (Platform.isAndroid) return "http://10.0.2.2:5000/";
    } catch (_) {}
    return "http://localhost:5000/";
  }

  static String get baseUrl => "${hostUrl}api/";

  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static void clearToken() {
    _token = null;
  }

  static Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> data, {String? token}) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      debugPrint("🔗 POST: $url");

      final headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${token ?? _token ?? ''}",
      };

      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(data),
      );

      return _handleResponse(response);
    } catch (e) {
      debugPrint("❌ POST Error: $e");
      return {'status': 500, 'body': {'error': e.toString()}};
    }
  }

  static Future<Map<String, dynamic>> get(String endpoint,
      {Map<String, String>? queryParams, String? token}) async {
    try {
      var url = Uri.parse(baseUrl + endpoint);
      
      if (queryParams != null && queryParams.isNotEmpty) {
        url = url.replace(queryParameters: queryParams);
      }

      debugPrint("🔗 GET: $url");

      final headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${token ?? _token ?? ''}",
      };

      final response = await http.get(url, headers: headers);

      return _handleResponse(response);
    } catch (e) {
      debugPrint("❌ GET Error: $e");
      return {'status': 500, 'body': {'error': e.toString()}};
    }
  }

  static Future<Map<String, dynamic>> put(
      String endpoint, Map<String, dynamic> data, {String? token}) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      debugPrint("🔗 PUT: $url");

      final headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${token ?? _token ?? ''}",
      };

      final response = await http.put(
        url,
        headers: headers,
        body: jsonEncode(data),
      );

      return _handleResponse(response);
    } catch (e) {
      debugPrint("❌ PUT Error: $e");
      return {'status': 500, 'body': {'error': e.toString()}};
    }
  }

  static Future<Map<String, dynamic>> delete(String endpoint, {String? token}) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      debugPrint("🔗 DELETE: $url");

      final headers = {
        "Content-Type": "application/json",
        "Authorization": "Bearer ${token ?? _token ?? ''}",
      };

      final response = await http.delete(url, headers: headers);

      return _handleResponse(response);
    } catch (e) {
      debugPrint("❌ DELETE Error: $e");
      return {'status': 500, 'body': {'error': e.toString()}};
    }
  }

  static Future<Map<String, dynamic>> multipart(
      String method, String endpoint, Map<String, String> fields,
      {required String fileKey, String? filePath, Uint8List? fileBytes, String? fileName, String? token}) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      debugPrint("🔗 $method Multipart: $url");

      final request = http.MultipartRequest(method, url);
      
      final usedToken = token ?? _token;
      if (usedToken != null) {
        request.headers['Authorization'] = 'Bearer $usedToken';
      }

      request.fields.addAll(fields);
      
      if (kIsWeb && fileBytes != null) {
        // Determine content type from filename
        String mimeType = 'image/jpeg';
        if (fileName != null) {
          if (fileName.toLowerCase().endsWith('.png')) {
            mimeType = 'image/png';
          } else if (fileName.toLowerCase().endsWith('.gif')) {
            mimeType = 'image/gif';
          } else if (fileName.toLowerCase().endsWith('.webp')) {
            mimeType = 'image/webp';
          }
        }
        request.files.add(http.MultipartFile.fromBytes(
          fileKey,
          fileBytes,
          filename: fileName ?? 'upload.jpg',
          contentType: MediaType.parse(mimeType),
        ));
      } else if (filePath != null) {
        request.files.add(await http.MultipartFile.fromPath(fileKey, filePath));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      return _handleResponse(response);
    } catch (e) {
      debugPrint("❌ Multipart Error: $e");
      return {'status': 500, 'body': {'error': e.toString()}};
    }
  }

  static Map<String, dynamic> _handleResponse(http.Response response) {
    dynamic responseBody;

    if (response.body.isEmpty) {
      responseBody = {'message': 'Empty response from server'};
    } else {
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> || decoded is List) {
          responseBody = decoded;
        } else {
          responseBody = {'message': decoded.toString()};
        }
      } catch (e) {
        responseBody = {'message': response.body.toString()};
      }
    }

    return {
      'status': response.statusCode,
      'body': responseBody,
    };
  }
}
