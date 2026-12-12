import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/driver_model.dart';
import '../services/auth_service.dart';
import '../widgets/app_text_field.dart';
import '../widgets/document_tile.dart';
import '../widgets/primary_button.dart';

class ProfilePage extends StatefulWidget {
  final DriverModel driver;
  const ProfilePage({super.key, required this.driver});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final name = TextEditingController(text: widget.driver.name);
  late final phone = TextEditingController(text: widget.driver.phone);
  late final city = TextEditingController(text: widget.driver.city);
  String? ktpFile;
  String? simFile;

  @override
  void dispose() {
    name.dispose(); phone.dispose(); city.dispose();
    super.dispose();
  }

  Future<void> _pick(bool isKtp) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && mounted) {
      setState(() {
        if (isKtp) {
          ktpFile = result.files.single.name;
        } else {
          simFile = result.files.single.name;
        }
      });
    }
  }

  Future<void> _save() async {
    final updated = widget.driver.copyWith(
      name: name.text.trim(), phone: phone.text.trim(), city: city.text.trim());
    await AuthService().saveProfile(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil berhasil disimpan.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Dokumen')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('Kelola informasi akun pengemudi',
          style: TextStyle(color: AppColors.greyText)),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.lightBlue,
            borderRadius: BorderRadius.circular(15)),
          child: Row(children: [
            const CircleAvatar(radius: 27, child: Text('AH')),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.driver.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('Pengemudi • ${widget.driver.city}',
                style: const TextStyle(color: AppColors.greyText, fontSize: 12)),
            ])),
          ]),
        ),
        const SizedBox(height: 23),
        AppTextField(label: 'Nama lengkap', hint: 'Nama lengkap', controller: name),
        const SizedBox(height: 15),
        AppTextField(label: 'Nomor telepon', hint: 'Nomor telepon',
          controller: phone, keyboardType: TextInputType.phone),
        const SizedBox(height: 15),
        AppTextField(label: 'Kota operasional', hint: 'Kota', controller: city),
        const SizedBox(height: 24),
        const Text('Dokumen pengemudi',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
        const SizedBox(height: 12),
        DocumentTile(title: 'KTP', status: ktpFile ?? 'Pilih dokumen KTP',
          statusColor: ktpFile == null ? Colors.orange : AppColors.green,
          onTap: () => _pick(true)),
        const SizedBox(height: 10),
        DocumentTile(title: 'SIM', status: simFile ?? 'Pilih dokumen SIM',
          statusColor: simFile == null ? Colors.orange : AppColors.green,
          onTap: () => _pick(false)),
        const SizedBox(height: 20),
        PrimaryButton(title: 'Simpan Perubahan', onPressed: _save),
      ]),
    );
  }
}
