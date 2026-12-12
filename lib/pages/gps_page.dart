import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../constants/app_colors.dart';
import '../painters/route_painter.dart';
import '../services/location_service.dart';
import '../widgets/info_card.dart';

class GpsPage extends StatefulWidget {
  const GpsPage({super.key});

  @override
  State<GpsPage> createState() => _GpsPageState();
}

class _GpsPageState extends State<GpsPage> {
  final locationService = LocationService();
  StreamSubscription<Position>? subscription;
  bool tracking = false;
  int seconds = 0;
  int points = 0;
  Timer? timer;
  Position? currentPosition;
  String? error;

  String get duration {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return '${h.toString().padLeft(2, '0')}:'
        '${m.toString().padLeft(2, '0')}:'
        '${s.toString().padLeft(2, '0')}';
  }

  Future<void> _toggleTracking() async {
    if (tracking) {
      await subscription?.cancel();
      timer?.cancel();
      setState(() => tracking = false);
      return;
    }

    try {
      await locationService.ensurePermission();
      setState(() {
        tracking = true;
        error = null;
      });
      subscription = locationService.positionStream().listen(
        (position) {
          if (!mounted) return;
          setState(() {
            currentPosition = position;
            points++;
          });
        },
        onError: (e) {
          if (mounted) setState(() {
            error = e.toString();
            tracking = false;
          });
        },
      );
      timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted && tracking) setState(() => seconds++);
      });
    } catch (e) {
      setState(() => error = e.toString().replaceFirst('Exception: ', ''));
    }
  }

  @override
  void dispose() {
    subscription?.cancel();
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pelacakan GPS')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Bagikan lokasi selama bertugas',
          style: TextStyle(color: AppColors.greyText)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: tracking ? const Color(0xFFE8F7EF) : AppColors.lightBlue,
            borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            Icon(Icons.gps_fixed,
              color: tracking ? AppColors.green : AppColors.primaryBlue),
            const SizedBox(width: 10),
            Expanded(child: Text(
              tracking ? 'GPS sedang digunakan' : 'GPS siap digunakan',
              style: const TextStyle(fontWeight: FontWeight.bold))),
          ]),
        ),
        if (error != null) ...[
          const SizedBox(height: 10),
          Text(error!, style: const TextStyle(color: Colors.red)),
        ],
        const SizedBox(height: 18),
        Container(
          height: 230,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF2F8),
            borderRadius: BorderRadius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: CustomPaint(
            painter: RoutePainter(),
            child: Center(
              child: currentPosition == null
                  ? const Text('Peta ilustrasi rute',
                      style: TextStyle(color: AppColors.navy))
                  : Container(
                      padding: const EdgeInsets.all(8),
                      color: Colors.white.withOpacity(.9),
                      child: Text(
                        '${currentPosition!.latitude.toStringAsFixed(5)}, '
                        '${currentPosition!.longitude.toStringAsFixed(5)}',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 23),
        const Text('Ringkasan sesi',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: InfoCard(title: 'Durasi', value: duration)),
          const SizedBox(width: 12),
          Expanded(child: InfoCard(title: 'Lokasi terekam', value: '$points titik')),
        ]),
        if (currentPosition != null) ...[
          const SizedBox(height: 12),
          Text('Koordinat: ${currentPosition!.latitude}, ${currentPosition!.longitude}',
            style: const TextStyle(fontSize: 11, color: AppColors.greyText)),
        ],
        const SizedBox(height: 22),
        SizedBox(
          height: 52,
          child: ElevatedButton.icon(
            onPressed: _toggleTracking,
            icon: Icon(tracking ? Icons.stop : Icons.location_on),
            label: Text(tracking ? 'Berhenti Pelacakan' : 'Mulai Pelacakan'),
            style: ElevatedButton.styleFrom(
              backgroundColor: tracking ? Colors.red : AppColors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          ),
        ),
      ]),
    );
  }
}
