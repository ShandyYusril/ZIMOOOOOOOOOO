import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';

class ApiService {
  static String? token;

  static Future<void> muatToken() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString(AppConfig.kunciToken);
  }

  static Future<void> simpanToken(String? nilai) async {
    final prefs = await SharedPreferences.getInstance();
    token = nilai;
    nilai == null ? await prefs.remove(AppConfig.kunciToken) : await prefs.setString(AppConfig.kunciToken, nilai);
  }

  static Future<Map<String, dynamic>> get(String path) => _kirim('GET', path);

  static Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body, {Duration? batasWaktu}) =>
      _kirim('POST', path, body, batasWaktu);

  // Untuk data yang ditampilkan: gagal = lempar Exception berisi pesan (ditangkap MuatData)
  static Future<Map<String, dynamic>> ambil(String path) async {
    final hasil = await get(path);
    if (hasil['success'] != true) throw Exception(hasil['message']);
    return hasil;
  }

  // Selalu mengembalikan map berisi success & message, tidak pernah melempar error
  static Future<Map<String, dynamic>> _kirim(String method, String path, [Map<String, dynamic>? body, Duration? batasWaktu]) async {
    final request = http.Request(method, Uri.parse('${AppConfig.baseUrl}/$path'));
    request.headers['Content-Type'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) request.body = jsonEncode(body);

    try {
      final response = await http.Response.fromStream(await request.send().timeout(batasWaktu ?? AppConfig.batasWaktuRequest));
      final hasil = jsonDecode(response.body) as Map<String, dynamic>;
      hasil['status'] = response.statusCode;
      return hasil;
    } on TimeoutException {
      return {'success': false, 'status': 0, 'message': 'Server tidak merespon, coba lagi'};
    } on FormatException {
      return {
        'success': false,
        'status': 0,
        'message': 'Respon server bukan JSON, cek error PHP di ${AppConfig.baseUrl}/$path',
      };
    } catch (e) {
      debugPrint('ApiService error: $e');
      return {'success': false, 'status': 0, 'message': 'Tidak bisa terhubung ke ${AppConfig.baseUrl}\n($e)'};
    }
  }
}
