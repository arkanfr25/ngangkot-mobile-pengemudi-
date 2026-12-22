import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/driver_model.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/document_tile.dart';
import '../widgets/primary_button.dart';
import 'auth_gate.dart';

class ProfilePage extends StatefulWidget {
  final DriverModel driver;
  const ProfilePage({super.key, required this.driver});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late DriverModel driver = widget.driver;
  final name = TextEditingController();
  final phone = TextEditingController();
  final city = TextEditingController();
  final nomorSim = TextEditingController();
  final alamat = TextEditingController();
  PlatformFile? ktpFile, simFile;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    _fill(widget.driver);
    _load();
  }

  @override
  void dispose() {
    for (final c in [name, phone, city, nomorSim, alamat]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill(DriverModel d) {
    name.text = d.name;
    phone.text = d.phone;
    city.text = d.city;
    nomorSim.text = d.nomorSim;
    alamat.text = d.alamat;
  }

  Future<void> _load() async {
    try {
      final d = await AuthService().currentDriver();
      if (d == null || !mounted) return;
      setState(() {
        driver = d;
        _fill(d);
      });
    } catch (_) {
      // Pakai data yang sudah ada jika server tidak terjangkau.
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(text)));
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
    setState(() => isKtp ? ktpFile = file : simFile = file);
  }

  Future<void> _save() async {
    setState(() => loading = true);
    try {
      final updated = await AuthService().updateProfile({
        'name': name.text.trim(),
        'phone': phone.text.trim(),
        'city': city.text.trim(),
        'nomor_sim': nomorSim.text.trim(),
        'alamat_domisili': alamat.text.trim(),
      }, ktp: ktpFile, sim: simFile);
      if (!mounted) return;
      _message('Profil berhasil disimpan.');
      if (updated.status != 'verified') {
        // Data SIM/dokumen berubah: kembali ke ruang tunggu
        Navigator.pushAndRemoveUntil(context,
            MaterialPageRoute(builder: (_) => const AuthGate()), (_) => false);
      } else {
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) _message(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String get _initials => driver.name
      .trim()
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .take(2)
      .map((w) => w[0].toUpperCase())
      .join();

  Widget _header() {
    final verified = driver.status == 'verified';
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Colors.white,
          child: Text(_initials,
              style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 15),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(driver.name,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(driver.email,
                style: const TextStyle(color: Colors.white70, fontSize: 12)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                verified ? '✓ Terverifikasi' : 'Belum terverifikasi',
                style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 11,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(title,
            style: const TextStyle(
                color: AppColors.navy,
                fontSize: 16,
                fontWeight: FontWeight.bold)),
        const SizedBox(height: 14),
        ...children,
      ]),
    );
  }

  Widget _document(String title, PlatformFile? file, bool isKtp) {
    final uploaded = driver.nomorSim.isNotEmpty;
    return DocumentTile(
      title: title,
      status: file?.name ??
          (uploaded ? 'Sudah diunggah • ketuk untuk ganti' : 'Belum diunggah'),
      statusColor: file != null || uploaded ? AppColors.green : Colors.orange,
      onTap: () => _pick(isKtp),
    );
  }

  @override
  Widget build(BuildContext context) {
    const gap = SizedBox(height: 14);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Dokumen')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        _header(),
        _section('Data Pribadi', [
          AppTextField(
              label: 'Nama lengkap', hint: 'Nama lengkap', controller: name),
          gap,
          AppTextField(
              label: 'Nomor telepon',
              hint: '08xxxxxxxxxx',
              controller: phone,
              keyboardType: TextInputType.phone),
          gap,
          AppTextField(
              label: 'Kota operasional', hint: 'Kota', controller: city),
          gap,
          AppTextField(
              label: 'Alamat domisili', hint: 'Alamat', controller: alamat),
        ]),
        _section('Dokumen Pengemudi', [
          AppTextField(
              label: 'Nomor SIM', hint: 'Nomor SIM', controller: nomorSim),
          gap,
          _document('KTP', ktpFile, true),
          const SizedBox(height: 10),
          _document('SIM', simFile, false),
          gap,
          const Text(
              'Mengubah nomor SIM atau foto dokumen membutuhkan verifikasi ulang oleh admin.',
              style: TextStyle(color: AppColors.greyText, fontSize: 12)),
        ]),
        const SizedBox(height: 20),
        PrimaryButton(
            title: 'Simpan Perubahan', onPressed: _save, loading: loading),
      ]),
    );
  }
}