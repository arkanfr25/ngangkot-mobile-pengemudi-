import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

class GuidePage extends StatelessWidget {
  const GuidePage({super.key});

  static const steps = [
    ('Lengkapi verifikasi', 'Setelah daftar, isi nomor SIM dan alamat, unggah foto KTP dan SIM, lalu tunggu persetujuan admin.'),
    ('Pilih armada', 'Buka Armada & Trayek, tambah angkot bila belum ada, pilih satu, lalu tekan Konfirmasi Armada.'),
    ('Aktifkan status', 'Nyalakan tombol status di dashboard saat mulai bertugas.'),
    ('Mulai perjalanan', 'Buka Pelacakan GPS, pastikan GPS dan internet aktif, lalu mulai perjalanan.'),
    ('Akhiri perjalanan', 'Hentikan perjalanan setelah selesai agar tersimpan di riwayat.'),
    ('Lihat riwayat', 'Buka Riwayat Perjalanan untuk melihat waktu dan durasi perjalanan.'),
    ('Perbarui profil', 'Buka Profil & Dokumen. Mengubah SIM atau dokumen membutuhkan verifikasi ulang.'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Panduan Pengemudi')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (var i = 0; i < steps.length; i++)
            Card(
              elevation: 0,
              color: AppColors.lightBlue,
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.navy,
                  foregroundColor: Colors.white,
                  child: Text('${i + 1}'),
                ),
                title: Text(steps[i].$1,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(steps[i].$2),
              ),
            ),
        ],
      ),
    );
  }
}