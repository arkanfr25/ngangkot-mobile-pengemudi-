
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/fleet_model.dart';

class FleetService {
  static const String _selectedFleetKey = 'selected_fleet';

  // Menyimpan armada yang telah dikonfirmasi.
  Future<void> saveSelectedFleet(FleetModel fleet) async {
    final prefs = await SharedPreferences.getInstance();

    final success = await prefs.setString(
      _selectedFleetKey,
      jsonEncode(fleet.toJson()),
    );

    if (!success) {
      throw Exception('Gagal menyimpan pilihan armada.');
    }
  }

  // Membaca armada yang telah dikonfirmasi.
  Future<FleetModel?> getSelectedFleet() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_selectedFleetKey);

    if (data == null) {
      return null;
    }

    try {
      return FleetModel.fromJson(
        jsonDecode(data) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  // Memeriksa apakah armada sudah dikonfirmasi.
  Future<bool> hasSelectedFleet() async {
    final fleet = await getSelectedFleet();
    return fleet != null;
  }

  // Menghapus pilihan armada.
  Future<void> clearSelectedFleet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedFleetKey);
  }
}