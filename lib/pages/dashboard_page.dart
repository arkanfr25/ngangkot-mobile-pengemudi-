import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/driver_model.dart';
import '../models/fleet_model.dart';

import '../services/auth_service.dart';
import '../services/fleet_service.dart';
import '../services/tracking_service.dart';

import '../widgets/dashboard_menu_card.dart';

import 'login_page.dart';
import 'profile_page.dart';
import 'fleet_page.dart';
import 'gps_page.dart';
import 'history_page.dart';
import 'guide_page.dart';
import '../services/history_service.dart';

class DashboardPage extends StatefulWidget {
  final DriverModel driver;

  const DashboardPage({
    super.key,
    required this.driver,
  });

  @override
  State<DashboardPage> createState() =>
      _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final AuthService authService = AuthService();
  final FleetService fleetService = FleetService();

  FleetModel? selectedFleet;

  bool isActive = false;
  bool loadingStatus = true;
  bool savingStatus = false;

  @override
  void initState() {
    super.initState();
    HistoryService.owner = widget.driver.email;
    loadStatus();
  }

  // Membaca status pengemudi dan armada terkonfirmasi.
  Future<void> loadStatus() async {
    try {
      final status =
          await authService.getOperationalStatus();

      final fleet =
          await fleetService.getSelectedFleet();

      if (status && fleet == null) {
        await authService.setOperationalStatus(false);
      }

      if (!mounted) return;

      setState(() {
        selectedFleet = fleet;
        isActive = status && fleet != null;
        loadingStatus = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        loadingStatus = false;
        isActive = false;
      });

      showMessage('Gagal membaca status: $e');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Membuka halaman armada.
  Future<void> openFleetPage() async {
    if (loadingStatus || savingStatus) return;

    if (isActive) {
      showMessage(
        'Nonaktifkan status operasional sebelum '
        'mengganti armada.',
      );
      return;
    }

    final confirmed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const FleetPage(),
      ),
    );

    if (!mounted) return;

    await loadStatus();

    if (!mounted) return;

    if (confirmed == true && selectedFleet != null) {
      showMessage(
        'Armada ${selectedFleet!.plateNumber} '
        'berhasil dikonfirmasi.',
      );
    }
  }

  // Validasi armada sebelum mengakses GPS.
  Future<void> openGpsPage() async {
    if (loadingStatus || savingStatus) return;

    if (selectedFleet == null) {
      showMessage(
        'Konfirmasi armada terlebih dahulu.',
      );

      await openFleetPage();
      return;
    }

    if (!mounted) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const GpsPage(),
      ),
    );

    if (!mounted) return;

    await loadStatus();
  }

  // Mengubah status operasional pengemudi.
  Future<void> toggleStatus(bool value) async {
    if (savingStatus || loadingStatus) return;

    if (value && selectedFleet == null) {
      showMessage(
        'Pilih dan konfirmasi armada terlebih dahulu.',
      );

      await openFleetPage();
      return;
    }

    setState(() {
      savingStatus = true;
    });

    try {
      final tracking = TrackingService();
      if (tracking.busy) return;
      if (!value && tracking.tracking) {
        await tracking.stop();
      }
      await authService.setOperationalStatus(value);

      if (!mounted) return;

      setState(() {
        isActive = value;
      });

      showMessage(value
          ? 'Status pengemudi aktif.'
          : tracking.error ?? 'Status pengemudi nonaktif.');
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal mengubah status: $e');
    } finally {
      if (mounted) {
        setState(() {
          savingStatus = false;
        });
      }
    }
  }

  // Logout.
  Future<void> logout() async {
    if (savingStatus || loadingStatus) return;

    try {
      final tracking = TrackingService();
      if (tracking.busy) {
        showMessage('Tunggu proses GPS selesai, lalu coba lagi.');
        return;
      }
      tracking.resetTracking();
      await authService.setOperationalStatus(false);
      await fleetService.clearSelectedFleet();
      await authService.logout();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      showMessage('Gagal keluar: $e');
    }
  }

  // Kartu armada yang digunakan.
  Widget buildSelectedFleet() {
    final fleet = selectedFleet;

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: openFleetPage,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.lightBlue,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.primaryBlue
                    .withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.directions_bus_outlined,
                color: AppColors.primaryBlue,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ARMADA TERPILIH',
                    style: TextStyle(
                      color: AppColors.primaryBlue,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    loadingStatus
                        ? 'Memuat armada...'
                        : fleet?.routeName ??
                            'Belum memilih armada',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.textDark,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    fleet?.plateNumber ??
                        'Pilih kendaraan untuk mulai bertugas',
                    style: const TextStyle(
                      color: AppColors.greyText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.chevron_right,
              color: AppColors.primaryBlue,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOperationalStatus() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(19),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'STATUS PENGEMUDI',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isActive
                          ? AppColors.green
                          : Colors.grey,
                      shape: BoxShape.circle,
                    ),
                  ),

                  const SizedBox(width: 6),

                  Text(
                    isActive ? 'Aktif' : 'Nonaktif',
                    style: TextStyle(
                      color: isActive
                          ? const Color(0xFF55D9A5)
                          : Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(width: 4),

                  Transform.scale(
                    scale: 0.75,
                    child: Switch.adaptive(
                      value: isActive,
                      onChanged:
                          loadingStatus || savingStatus
                              ? null
                              : toggleStatus,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppColors.green,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: Colors.white30,
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            loadingStatus
                ? 'Memeriksa status...'
                : isActive
                    ? 'Siap Beroperasi'
                    : 'Sedang Tidak Bertugas',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            loadingStatus
                ? 'Mohon tunggu sebentar'
                : selectedFleet == null
                    ? 'Konfirmasi armada terlebih dahulu'
                    : isActive
                        ? 'Pengemudi tersedia untuk bertugas'
                        : 'Aktifkan status jika mulai bekerja',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 10),

            Text(
              'Halo, ${widget.driver.name}!',
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),

            const SizedBox(height: 5),

            const Text(
              'Siap untuk mulai beroperasi?',
              style: TextStyle(
                color: AppColors.greyText,
              ),
            ),

            const SizedBox(height: 24),

            buildSelectedFleet(),

            const SizedBox(height: 14),

            buildOperationalStatus(),

            const SizedBox(height: 27),

            const Text(
              'Menu utama',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics:
                  const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.12,
              children: [
                DashboardMenuCard(
                  icon: Icons.person_outline,
                  title: 'Profil & Dokumen',
                  subtitle: 'Periksa data diri',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProfilePage(
                          driver: widget.driver,
                        ),
                      ),
                    );
                  },
                ),

                DashboardMenuCard(
                  icon: Icons.directions_bus_outlined,
                  title: 'Armada & Trayek',
                  subtitle: 'Pilih kendaraan',
                  onTap: openFleetPage,
                ),

                DashboardMenuCard(
                  icon: Icons.my_location,
                  title: 'Pelacakan GPS',
                  subtitle: selectedFleet == null
                      ? 'Pilih armada dahulu'
                      : 'Mulai berbagi lokasi',
                  onTap: openGpsPage,
                ),

                DashboardMenuCard(
                  icon: Icons.history,
                  title: 'Riwayat Perjalanan',
                  subtitle: 'Lihat aktivitas',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const HistoryPage(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GuidePage()),
              ),
              icon: const Icon(Icons.menu_book_outlined),
              label: const Text('Panduan Pengemudi'),
            ),

            const SizedBox(height: 22),

            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pengingat',
                    style: TextStyle(
                      color: Color(0xFF936A32),
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 8),

                  Text(
                    'Pastikan GPS aktif saat mulai bertugas.',
                    style: TextStyle(
                      color: Color(0xFF927C5B),
                      fontSize: 12,
                    ),
                  ),

                  SizedBox(height: 5),

                  Text(
                    'Periksa kembali trayek yang dipilih.',
                    style: TextStyle(
                      color: Color(0xFF927C5B),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: logout,
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
            ),
          ],
        ),
      ),
    );
  }
}