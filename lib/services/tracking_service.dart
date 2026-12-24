import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '../models/fleet_model.dart';
import 'api_config.dart';
import 'auth_service.dart';
import 'history_service.dart';

class _TrackingRejected implements Exception {
  const _TrackingRejected(this.message);
  final String message;

  @override
  String toString() => message;
}

class TrackingService extends ChangeNotifier {
  static final TrackingService _instance = TrackingService._internal();

  factory TrackingService() => _instance;

  TrackingService._internal();

  final AuthService _authService = AuthService();

  Timer? _locationTimer;
  Timer? _durationTimer;

  Future<void>? _pendingUpdate;

  FleetModel? _fleet;
  DateTime? _startedAt;
  DateTime? lastUpdatedAt;

  bool tracking = false;
  bool busy = false;
  bool connected = false;

  String? error;
  int points = 0;

  FleetModel? get activeFleet => _fleet;

  Duration get duration {
    if (_startedAt == null) return Duration.zero;
    return DateTime.now().difference(_startedAt!);
  }

  String get formattedDuration {
    final d = duration;

    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');

    return '$h:$m:$s';
  }

  Future<void> _ensurePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();

    if (!enabled) {
      throw Exception('Aktifkan GPS perangkat terlebih dahulu.');
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Izin lokasi belum diberikan.');
    }
  }

  Future<Position> _getPosition() async {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  Future<void> _request(
    String action,
    Map<String, dynamic> data,
  ) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/driver/tracking/$action'),
          headers: {
            ...await _authService.authorizedHeaders(),
            'Content-Type': 'application/json',
          },
          body: jsonEncode(data),
        )
        .timeout(const Duration(seconds: 30));

    if (response.statusCode == 401) {
      throw const _TrackingRejected('Sesi berakhir. Silakan masuk kembali.');
    }
    if (response.statusCode == 403) {
      throw const _TrackingRejected('Akun pengemudi belum terverifikasi.');
    }
    if (response.statusCode == 404) {
      throw const _TrackingRejected(
          'Armada tidak ditemukan. Pilih ulang armada.');
    }
    if (response.statusCode == 409) {
      throw const _TrackingRejected('Perjalanan sudah berakhir.');
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Server mengembalikan HTTP ${response.statusCode}.',
      );
    }

    final result = jsonDecode(response.body);

    if (result['success'] != true) {
      throw Exception(
        result['message'] ?? 'Permintaan tracking gagal.',
      );
    }
  }

  Future<void> start(FleetModel fleet) async {
    if (tracking || busy) return;

    busy = true;
    error = null;
    notifyListeners();

    try {
      await _ensurePermission();

      final position = await _getPosition();

      await _request('start', {
        'angkot_id': fleet.id,
        'latitude': position.latitude,
        'longitude': position.longitude,
      });

      _fleet = fleet;
      _startedAt = DateTime.now();

      tracking = true;
      connected = true;
      points = 1;
      lastUpdatedAt = DateTime.now();

      _locationTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => _scheduleUpdate(),
      );

      _durationTimer = Timer.periodic(
        const Duration(seconds: 1),
        (_) => notifyListeners(),
      );

      await _authService.setOperationalStatus(true);
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  void _scheduleUpdate() {
    if (!tracking || busy || _pendingUpdate != null) {
      return;
    }

    _pendingUpdate = _updateLocation().whenComplete(() {
      _pendingUpdate = null;
    });
  }

  Future<void> _updateLocation() async {
    final fleet = _fleet;

    if (!tracking || fleet == null) return;

    try {
      final position = await _getPosition();

      if (!tracking || busy || _fleet != fleet) return;
      await _request('update', {
        'angkot_id': fleet.id,
        'latitude': position.latitude,
        'longitude': position.longitude,
      });

      if (!tracking || _fleet != fleet) return;
      points++;
      lastUpdatedAt = DateTime.now();
      connected = true;
      error = null;
    } on _TrackingRejected catch (e) {
      if (!tracking || _fleet != fleet) return;
      resetTracking();
      error = e.message;
      await _authService.setOperationalStatus(false);
    } catch (e) {
      if (!tracking || _fleet != fleet) return;
      connected = false;
      error = 'Lokasi belum terkirim. '
          'Sistem akan mencoba kembali.';
    }

    notifyListeners();
  }

  Future<void> stop() async {
    final fleet = _fleet;

    if (!tracking || busy || fleet == null) return;

    busy = true;
    error = null;
    // Penghentian di perangkat harus tetap berlaku saat jaringan putus.
    // Catat data perjalanan sebelum dikosongkan
    final trip = {
      'plate': fleet.plateNumber,
      'route': fleet.routeName,
      'start': _startedAt!.toIso8601String(),
      'end': DateTime.now().toIso8601String(),
      'duration': formattedDuration,
    };
    resetTracking();

    try {
      await HistoryService().add(trip);

      // Tunggu request update sebelumnya selesai.
      await _pendingUpdate;

      await _request('stop', {
        'angkot_id': fleet.id,
      });
    } catch (e) {
      error = 'GPS dihentikan. Lokasi terakhir bisa terlihat hingga 90 detik.';
    } finally {
      busy = false;
      notifyListeners();
      await _authService.setOperationalStatus(false);
    }
  }

  // Always cancel device timers on sign-out, even when the server is offline.
  void resetTracking() {
    _locationTimer?.cancel();
    _durationTimer?.cancel();

    tracking = false;
    connected = false;
    error = null;

    _fleet = null;
    _startedAt = null;
    lastUpdatedAt = null;
    points = 0;

    notifyListeners();
  }
}