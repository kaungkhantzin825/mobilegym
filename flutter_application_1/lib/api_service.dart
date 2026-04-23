import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // API Configuration - set useProd to true for production
  static const bool useProd = true;

  static String get _host {
    if (useProd) return 'gym.pnpmyamnmar.com';
    if (!kIsWeb && Platform.isAndroid) return '10.0.2.2';
    return '127.0.0.1';
  }

  static String get _scheme => useProd ? 'https' : 'http';
  static String get _port => useProd ? '' : ':8000';

  static String get baseUrl => '$_scheme://$_host$_port/api';
  static String get storageUrl =>
      '$_scheme://$_host$_port/storage'; // for photo URLs

  /// Fix photo URLs from backend to use correct host for Android emulator
  static String fixPhotoUrl(String? url) {
    if (url == null || url.isEmpty) return '';

    // If running on Android emulator in development, replace localhost URLs
    if (!kIsWeb && Platform.isAndroid && !useProd) {
      return url
          .replaceAll('http://127.0.0.1:8000', 'http://10.0.2.2:8000')
          .replaceAll('http://localhost:8000', 'http://10.0.2.2:8000');
    }

    return url;
  }

  static Future<Map<String, String>> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> get(String endpoint) async {
    final headers = await _getHeaders();
    return http.get(Uri.parse('$baseUrl$endpoint'), headers: headers);
  }

  static Future<http.Response> post(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    return http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(data),
    );
  }

  static Future<http.Response> delete(String endpoint) async {
    final headers = await _getHeaders();
    return http.delete(Uri.parse('$baseUrl$endpoint'), headers: headers);
  }

  static Future<http.Response> patch(
    String endpoint,
    Map<String, dynamic> data,
  ) async {
    final headers = await _getHeaders();
    return http.patch(
      Uri.parse('$baseUrl$endpoint'),
      headers: headers,
      body: jsonEncode(data),
    );
  }

  static Future<http.StreamedResponse> uploadMeal(
    String endpoint,
    String name,
    String imagePath,
  ) async {
    final headers = await _getHeaders();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );
    request.headers.addAll(headers);
    request.headers.remove(
      'Content-Type',
    ); // Multipart sets its own content type boundary

    request.fields['name'] = name;
    request.fields['meal_time'] = DateTime.now().toIso8601String();

    request.files.add(await http.MultipartFile.fromPath('photo', imagePath));

    return request.send();
  }

  static Future<http.StreamedResponse> uploadProfileWithPhoto(
    String endpoint,
    Map<String, dynamic> data,
    String? imagePath,
  ) async {
    final headers = await _getHeaders();
    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl$endpoint'),
    );
    request.headers.addAll(headers);
    request.headers.remove(
      'Content-Type',
    ); // Multipart sets its own content type boundary

    // Add all text fields
    data.forEach((key, value) {
      if (value != null) {
        request.fields[key] = value.toString();
      }
    });

    // Add photo if provided and file exists
    if (imagePath != null && imagePath.isNotEmpty) {
      final file = File(imagePath);
      if (await file.exists()) {
        request.files.add(
          await http.MultipartFile.fromPath('profile_photo', imagePath),
        );
      }
    }

    return request.send();
  }
}
