
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/fleet_model.dart';
import '../services/fleet_service.dart';
import '../services/tracking_service.dart';

class GpsPage extends StatefulWidget {
  const GpsPage({super.key});

  @override
  State<GpsPage> createState() => _GpsPageState();
}

class _GpsPageState extends State<GpsPage> {
  final FleetService fleetService = FleetService();
  final TrackingService trackingService = TrackingService();

  FleetModel? selectedFleet;
  bool loading = true;

  @override
  void initState() {
    super.initState();

    trackingService.addListener(_refresh);
    _loadFleet();
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _loadFleet() async {
    final fleet = trackingService.activeFleet ??
        await fleetService.getSelectedFleet();

    if (!mounted) return;

    setState(() {
      selectedFleet = fleet;
      loading = false;
    });
  }

  Future<void> _toggleTracking() async {
    final fleet = selectedFleet;

    if (fleet == null || trackingService.busy) return;

    if (trackingService.tracking) {
      await trackingService.stop();
    } else {
      await trackingService.start(fleet);
    }
  }

  @override
  void dispose() {
    // Hanya melepas listener UI.
    // Tracking tidak dihentikan ketika kembali ke dashboard.
    trackingService.removeListener(_refresh);
    super.dispose();
  }

  Widget _buildFleetCard() {
    final fleet = selectedFleet;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightBlue,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.directions_bus_outlined,
            size: 34,
            color: AppColors.primaryBlue,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ARMADA TERPILIH',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  fleet?.routeName ?? 'Belum memilih armada',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  fleet?.plateNumber ?? '-',
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.greyText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard() {
    final active = trackingService.tracking;
    final connected = trackingService.connected;

    final color = active
        ? connected
            ? AppColors.green
            : Colors.orange.shade800
        : AppColors.greyText;

    final status = active
        ? connected
            ? 'Sedang Beroperasi'
            : 'Koneksi Terganggu'
        : 'Belum Beroperasi';

    final description = active
        ? connected
            ? 'Lokasi angkot Anda sedang dibagikan '
                'kepada penumpang.'
            : 'Lokasi belum berhasil dikirim. '
                'Pastikan internet dan GPS aktif.'
        : 'Mulai perjalanan untuk membagikan '
            'lokasi angkot kepada penumpang.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(26),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              active
                  ? Icons.location_on
                  : Icons.location_off_outlined,
              size: 42,
              color: color,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            status,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              height: 1.5,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDurationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text(
            'Durasi operasional',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.greyText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            trackingService.formattedDuration,
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          if (trackingService.lastUpdatedAt != null) ...[
            const SizedBox(height: 8),
            const Text(
              'Lokasi berhasil diperbarui',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.green,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrackingButton() {
    final active = trackingService.tracking;
    final busy = trackingService.busy;

    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: busy || selectedFleet == null
            ? null
            : _toggleTracking,
        icon: busy
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
            : Icon(
                active ? Icons.stop : Icons.play_arrow,
                size: 26,
              ),
        label: Text(
          busy
              ? 'Mohon tunggu...'
              : active
                  ? 'Akhiri Perjalanan'
                  : 'Mulai Perjalanan',
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              active ? Colors.red.shade700 : AppColors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pelacakan GPS'),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildFleetCard(),

                const SizedBox(height: 20),

                _buildStatusCard(),

                const SizedBox(height: 18),

                _buildDurationCard(),

                if (trackingService.error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      trackingService.error!,
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                _buildTrackingButton(),

                const SizedBox(height: 18),

                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: AppColors.greyText,
                      size: 20,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pastikan GPS dan koneksi internet '
                        'tetap aktif selama beroperasi.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.greyText,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
