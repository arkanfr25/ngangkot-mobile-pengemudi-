import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HistoryService {
  // Diisi dashboard agar riwayat tiap akun terpisah
  static String owner = '';
  static String get _key => 'trip_history_$owner';

  Future<List<Map<String, dynamic>>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? [])
        .map((e) => jsonDecode(e) as Map<String, dynamic>)
        .toList();
  }

  // Riwayat terbaru disimpan paling atas
  Future<void> add(Map<String, dynamic> trip) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _key, [jsonEncode(trip), ...prefs.getStringList(_key) ?? []]);
  }
}