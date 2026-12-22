import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/driver_model.dart';

class AuthService {
    static const _env = String.fromEnvironment('API_BASE_URL');
  static const _base = _env != ''
      ? _env
      : (identical(0, 0.0)
          ? 'http://127.0.0.1:8000/api' 
          : 'http://10.0.2.2:8000/api'); 
  static const _tokenKey = 'token';
  static const _activeKey = 'driver_is_active';

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _parse(http.Response r) {
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    if (r.statusCode >= 300) {
      throw Exception(body['message'] ?? 'Gagal (${r.statusCode})');
    }
    return body;
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String city,
    required String password,
  }) async {
    _parse(await http.post(Uri.parse('$_base/driver/register'), headers: {
      'Accept': 'application/json'
    }, body: {
      'name': name,
      'email': email,
      'phone': phone,
      'city': city,
      'password': password,
    }));
  }

  Future<DriverModel> login(String email, String password) async {
    final data = _parse(await http.post(Uri.parse('$_base/driver/login'),
        headers: {'Accept': 'application/json'},
        body: {'email': email, 'password': password}));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, data['token']);
    return DriverModel.fromJson(data['driver']);
  }

  Future<DriverModel?> currentDriver() async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(_tokenKey) == null) return null;

    final r = await http.get(Uri.parse('$_base/driver/me'),
        headers: await _headers());
    if (r.statusCode == 401) {
      await prefs.remove(_tokenKey);
      return null;
    }
    return DriverModel.fromJson(_parse(r)['driver']);
  }

  Future<DriverModel> updateProfile(Map<String, String> fields,
      {PlatformFile? ktp, PlatformFile? sim}) async {
    final req = http.MultipartRequest('POST', Uri.parse('$_base/driver/profile'))
      ..headers.addAll(await _headers())
      ..fields.addAll(fields);

    for (final e in {'foto_ktp': ktp, 'foto_sim': sim}.entries) {
      final file = e.value;
      if (file?.bytes != null) {
        req.files.add(http.MultipartFile.fromBytes(e.key, file!.bytes!,
            filename: file.name));
      }
    }

    final r = await http.Response.fromStream(await req.send());
    return DriverModel.fromJson(_parse(r)['driver']);
  }

  Future<bool> getOperationalStatus() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_activeKey) ?? false;
  }

  Future<void> setOperationalStatus(bool active) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_activeKey, active);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    try {
      await http.post(Uri.parse('$_base/driver/logout'),
          headers: await _headers());
    } catch (_) {
      // Server tidak terjangkau: tetap keluar di perangkat ini.
    } finally {
      await prefs.remove(_tokenKey);
      await prefs.setBool(_activeKey, false);
    }
  }
}