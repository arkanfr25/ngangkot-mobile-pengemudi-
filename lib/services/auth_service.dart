
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/driver_model.dart';

class AuthService {
  static const String _driverKey = 'driver_profile';
  static const String _emailKey = 'driver_email';
  static const String _passwordKey = 'driver_password';
  static const String _loginKey = 'is_logged_in';
  static const String _activeKey = 'driver_is_active';

  // MEMBACA SESSION
  Future<DriverModel?> currentDriver() async {
    final prefs = await SharedPreferences.getInstance();

    final isLoggedIn = prefs.getBool(_loginKey) ?? false;

    if (!isLoggedIn) return null;

    final raw = prefs.getString(_driverKey);

    if (raw == null) {
      await prefs.setBool(_loginKey, false);
      return null;
    }

    return DriverModel.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );
  }

  // REGISTRASI
  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String city,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    final existingEmail = prefs.getString(_emailKey);
    final existingProfile = prefs.getString(_driverKey);

    if (existingEmail == email && existingProfile != null) {
      throw Exception('Email sudah terdaftar. Silakan login.');
    }

    final driver = DriverModel(
      name: name,
      email: email,
      phone: phone,
      city: city,
    );

    await prefs.setString(_emailKey, email);
    await prefs.setString(_passwordKey, password);
    await prefs.setString(
      _driverKey,
      jsonEncode(driver.toJson()),
    );

    await prefs.setBool(_loginKey, false);
    await prefs.setBool(_activeKey, false);
  }

  // LOGIN
  Future<DriverModel> login(
    String email,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    final savedEmail = prefs.getString(_emailKey);
    final savedPassword = prefs.getString(_passwordKey);
    final raw = prefs.getString(_driverKey);

    if (savedEmail == null ||
        savedPassword == null ||
        raw == null) {
      throw Exception('Akun belum terdaftar. Silakan daftar dahulu.');
    }

    if (email.trim().toLowerCase() != savedEmail.toLowerCase() ||
        password != savedPassword) {
      throw Exception('Email atau kata sandi salah.');
    }

    final driver = DriverModel.fromJson(
      jsonDecode(raw) as Map<String, dynamic>,
    );

    await prefs.setBool(_loginKey, true);

    return driver;
  }

  // MEMBACA STATUS OPERASIONAL
  Future<bool> getOperationalStatus() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getBool(_activeKey) ?? false;
  }

  // MENGUBAH STATUS OPERASIONAL
  Future<void> setOperationalStatus(bool active) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_activeKey, active);
  }

  // SIMPAN PROFIL
  Future<void> saveProfile(DriverModel driver) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _driverKey,
      jsonEncode(driver.toJson()),
    );
  }

  // LOGOUT
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    // Logout otomatis menonaktifkan pengemudi.
    await prefs.setBool(_activeKey, false);

    // Akun tetap tersimpan.
    await prefs.setBool(_loginKey, false);
  }
}
