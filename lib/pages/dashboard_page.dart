
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/driver_model.dart';
import '../services/auth_service.dart';
import '../widgets/dashboard_menu_card.dart';

import 'login_page.dart';
import 'profile_page.dart';
import 'fleet_page.dart';
import 'gps_page.dart';
import 'history_page.dart';

class DashboardPage extends StatefulWidget {
  final DriverModel driver;

  const DashboardPage({
    super.key,
    required this.driver,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final AuthService authService = AuthService();

  bool isActive = false;
  bool loadingStatus = true;
  bool savingStatus = false;

  @override
  void initState() {
    super.initState();
    loadStatus();
  }

  // MEMBACA STATUS TERSIMPAN
  Future<void> loadStatus() async {
    final status = await authService.getOperationalStatus();

    if (!mounted) return;

    setState(() {
      isActive = status;
      loadingStatus = false;
    });
  }

  // MENGUBAH STATUS PENGEMUDI
  Future<void> toggleStatus(bool value) async {
    if (savingStatus) return;

    setState(() {
      isActive = value;
      savingStatus = true;
    });

    try {
      await authService.setOperationalStatus(value);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            value
                ? 'Status pengemudi aktif.'
                : 'Status pengemudi nonaktif.',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isActive = !value;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah status: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          savingStatus = false;
        });
      }
    }
  }

  // LOGOUT
  Future<void> logout() async {
    await authService.logout();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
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

            // HEADER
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

            // STATUS PENGEMUDI
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(19),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // JUDUL DAN STATUS KECIL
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
                              onChanged: loadingStatus ||
                                      savingStatus
                                  ? null
                                  : toggleStatus,
                              activeThumbColor: Colors.white,
                              activeTrackColor: AppColors.green,
                              inactiveThumbColor: Colors.white,
                              inactiveTrackColor:
                                  Colors.white30,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // KETERANGAN STATUS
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
            ),

            const SizedBox(height: 27),

            // MENU UTAMA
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
              physics: const NeverScrollableScrollPhysics(),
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
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FleetPage(),
                      ),
                    );
                  },
                ),

                DashboardMenuCard(
                  icon: Icons.my_location,
                  title: 'Pelacakan GPS',
                  subtitle: 'Mulai berbagi lokasi',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GpsPage(),
                      ),
                    );
                  },
                ),

                DashboardMenuCard(
                  icon: Icons.history,
                  title: 'Riwayat Perjalanan',
                  subtitle: 'Lihat aktivitas',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HistoryPage(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 22),

            // PENGINGAT
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.warningBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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

            // LOGOUT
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
