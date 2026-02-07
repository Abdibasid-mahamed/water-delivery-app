import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static String get hostUrl {
    if (kIsWeb) return "http://localhost:5000/";
    try {
      if (Platform.isAndroid) return "http://10.0.2.2:5000/";
    } catch (_) {}
    return "http://localhost:5000/";
  }

  static String get baseUrl => "${hostUrl}api/";

  static Future<Map<String, dynamic>> post(
      String endpoint, Map<String, dynamic> data, {String? token}) async {
    return _request('POST', endpoint, data: data, token: token);
  }

  static Future<Map<String, dynamic>> get(String endpoint, {String? token}) async {
    return _request('GET', endpoint, token: token);
  }

  static Future<Map<String, dynamic>> put(
      String endpoint, Map<String, dynamic> data, {String? token}) async {
    return _request('PUT', endpoint, data: data, token: token);
  }

  static Future<Map<String, dynamic>> delete(String endpoint, {String? token}) async {
    return _request('DELETE', endpoint, token: token);
  }

  static Future<Map<String, dynamic>> multipart(
      String method, String endpoint, Map<String, String> fields,
      {required String fileKey, String? filePath, Uint8List? fileBytes, String? fileName, String? token}) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      if (kDebugMode) print("🔗 $method Multipart Requesting: $url");

      final request = http.MultipartRequest(method, url);
      
      if (token != null) {
        request.headers['Authorization'] = 'Bearer $token';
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

      dynamic responseBody;
      if (response.body.isEmpty) {
        responseBody = {'message': 'Empty response from server'};
      } else {
        try {
          responseBody = jsonDecode(response.body);
        } catch (e) {
          responseBody = {'message': response.body};
        }
      }

      return {
        'status': response.statusCode,
        'body': responseBody,
      };
    } catch (e) {
      if (kDebugMode) print("❌ ApiService Multipart Error: $e");
      return {
        'status': 500,
        'body': {'error': e.toString()},
      };
    }
  }

  static Future<Map<String, dynamic>> _request(String method, String endpoint,
      {Map<String, dynamic>? data, String? token}) async {
    try {
      final url = Uri.parse(baseUrl + endpoint);
      if (kDebugMode) print("🔗 $method Requesting: $url");

      final headers = {
        "Content-Type": "application/json",
        if (token != null) "Authorization": "Bearer $token",
      };

      http.Response response;
      switch (method) {
        case 'GET':
          response = await http.get(url, headers: headers);
          break;
        case 'PUT':
          response = await http.put(url, headers: headers, body: jsonEncode(data));
          break;
        case 'DELETE':
          response = await http.delete(url, headers: headers);
          break;
        case 'POST':
        default:
          response = await http.post(url, headers: headers, body: jsonEncode(data));
          break;
      }

      dynamic responseBody;
      if (response.body.isEmpty) {
        responseBody = {'message': 'Empty response from server'};
      } else {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            responseBody = decoded;
          } else if (decoded is List) {
            responseBody = {'data': decoded};
          } else {
            responseBody = {'message': decoded.toString()};
          }
        } catch (e) {
          responseBody = {'message': response.body};
        }
      }

      return {
        'status': response.statusCode,
        'body': responseBody,
      };
    } catch (e) {
      if (kDebugMode) print("❌ ApiService Error: $e");
      return {
        'status': 500,
        'body': {'error': e.toString()},
      };
    }
  }
}
