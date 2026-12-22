import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/fleet_model.dart';
import 'tracking_service.dart';

class FleetService {
  static const String _selectedFleetKey = 'selected_fleet';

  Future<dynamic> _call(String method, String path,
      [Map<String, String>? body]) async {
    final prefs = await SharedPreferences.getInstance();
    final request = http.Request(
        method, Uri.parse('${TrackingService.baseUrl}/driver/$path'))
      ..headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Bearer ${prefs.getString('token')}',
      });
    if (body != null) request.bodyFields = body;

    final response = await http.Response.fromStream(await request.send());
    final data = jsonDecode(response.body);
    if (response.statusCode >= 300) {
      throw Exception(data['message'] ?? 'Gagal (${response.statusCode})');
    }
    return data;
  }

  Future<List<FleetModel>> getFleets() async =>
      (await _call('GET', 'angkot') as List)
          .map((e) => FleetModel.fromJson(e))
          .toList();

  Future<List<dynamic>> getTrayeks() async => await _call('GET', 'trayeks');

  Future<void> saveFleet(String plate, int trayekId, {int? id}) => _call(
      id == null ? 'POST' : 'PUT',
      id == null ? 'angkot' : 'angkot/$id',
      {'plat_nomor': plate, 'trayek_id': '$trayekId'});

  Future<void> deleteFleet(int id) => _call('DELETE', 'angkot/$id');

  Future<void> saveSelectedFleet(FleetModel fleet) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedFleetKey, jsonEncode(fleet.toJson()));
  }

  Future<FleetModel?> getSelectedFleet() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_selectedFleetKey);
    if (data == null) return null;
    try {
      return FleetModel.fromJson(jsonDecode(data));
    } catch (_) {
      return null;
    }
  }

  Future<bool> hasSelectedFleet() async => await getSelectedFleet() != null;

  Future<void> clearSelectedFleet() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_selectedFleetKey);
  }
}