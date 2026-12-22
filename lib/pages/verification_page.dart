import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/driver_model.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/document_tile.dart';
import '../widgets/primary_button.dart';
import 'dashboard_page.dart';
import 'login_page.dart';

/// Ruang tunggu verifikasi: unggah KTP/SIM dan cek status.
class VerificationPage extends StatefulWidget {
  final DriverModel driver;
  const VerificationPage({super.key, required this.driver});

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  late DriverModel driver = widget.driver;
  late final nomorSim = TextEditingController(text: widget.driver.nomorSim);
  late final alamat = TextEditingController(text: widget.driver.alamat);

  PlatformFile? ktpFile, simFile;
  Timer? timer;
  bool loading = false;
  bool moved = false;

  // Sudah pernah mengirim dokumen
  bool get submitted => driver.nomorSim.isNotEmpty;
  bool get rejected => driver.status == 'rejected';

  @override
  void initState() {
    super.initState();
    // Cek status otomatis setiap 10 detik
    timer = Timer.periodic(
        const Duration(seconds: 10), (_) => _checkStatus(silent: true));
  }

  @override
  void dispose() {
    timer?.cancel();
    nomorSim.dispose();
    alamat.dispose();
    super.dispose();
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
  }

  void _goTo(Widget page) {
    if (moved) return;
    moved = true;
    timer?.cancel();
    Navigator.pushAndRemoveUntil(
        context, MaterialPageRoute(builder: (_) => page), (_) => false);
  }

  Future<void> _checkStatus({bool silent = false}) async {
    try {
      final latest = await AuthService().currentDriver();
      if (!mounted || moved) return;

      if (latest == null) {
        _goTo(const LoginPage());
      } else if (latest.status == 'verified') {
        _goTo(DashboardPage(driver: latest));
      } else {
        setState(() => driver = latest);
        if (!silent) {
          _message(latest.status == 'rejected'
              ? 'Pendaftaran ditolak admin.'
              : 'Masih menunggu verifikasi admin.');
        }
      }
    } catch (_) {
      if (mounted && !silent) _message('Tidak bisa menghubungi server.');
    }
  }

  Future<void> _pick(bool isKtp) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
      withData: true,
    );
    if (result == null || !mounted) return;

    final file = result.files.single;
    if (file.size > 2 * 1024 * 1024) {
      _message('Ukuran foto maksimal 2 MB.');
      return;
    }
    setState(() {
      if (isKtp) {
        ktpFile = file;
      } else {
        simFile = file;
      }
    });
  }

  Future<void> _send() async {
    if (nomorSim.text.trim().isEmpty || alamat.text.trim().isEmpty) {
      _message('Nomor SIM dan alamat wajib diisi.');
      return;
    }
    if (!submitted && (ktpFile == null || simFile == null)) {
      _message('Pilih foto KTP dan SIM terlebih dahulu.');
      return;
    }

    setState(() => loading = true);
    try {
      final updated = await AuthService().updateProfile({
        'name': driver.name,
        'phone': driver.phone,
        'city': driver.city,
        'nomor_sim': nomorSim.text.trim(),
        'alamat_domisili': alamat.text.trim(),
      }, ktp: ktpFile, sim: simFile);
      if (!mounted || moved) return;
      setState(() {
        driver = updated;
        ktpFile = null;
        simFile = null;
      });
      _message('Dokumen terkirim ke admin.');
    } catch (e) {
      if (mounted) _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _logout() async {
    timer?.cancel();
    await AuthService().logout();
    if (mounted) _goTo(const LoginPage());
  }

  @override
  Widget build(BuildContext context) {
    final showForm = !submitted || rejected;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verifikasi Pengemudi'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Icon(
            rejected
                ? Icons.cancel_outlined
                : showForm
                    ? Icons.upload_file
                    : Icons.hourglass_top,
            size: 60,
            color: rejected ? Colors.red : AppColors.primaryBlue,
          ),
          const SizedBox(height: 14),
          Text(
            rejected
                ? 'Pendaftaran ditolak. Perbaiki data lalu kirim ulang.'
                : showForm
                    ? 'Halo ${driver.name}, lengkapi dokumen Anda.'
                    : 'Dokumen terkirim. Menunggu persetujuan admin.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          if (showForm) ...[
            AppTextField(
                label: 'Nomor SIM', hint: 'Nomor SIM', controller: nomorSim),
            const SizedBox(height: 15),
            AppTextField(
                label: 'Alamat domisili', hint: 'Alamat', controller: alamat),
            const SizedBox(height: 18),
            DocumentTile(
              title: 'Foto KTP',
              status: ktpFile?.name ?? 'Pilih foto KTP (maks. 2 MB)',
              statusColor: ktpFile == null ? Colors.orange : AppColors.green,
              onTap: () => _pick(true),
            ),
            const SizedBox(height: 10),
            DocumentTile(
              title: 'Foto SIM',
              status: simFile?.name ?? 'Pilih foto SIM (maks. 2 MB)',
              statusColor: simFile == null ? Colors.orange : AppColors.green,
              onTap: () => _pick(false),
            ),
            const SizedBox(height: 22),
            PrimaryButton(
                title: 'Kirim ke Admin', onPressed: _send, loading: loading),
            const SizedBox(height: 10),
          ],
          OutlinedButton.icon(
            onPressed: () => _checkStatus(),
            icon: const Icon(Icons.refresh),
            label: const Text('Cek Status'),
          ),
        ],
      ),
    );
  }
}