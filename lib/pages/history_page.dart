import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Perjalanan')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.history, size: 70, color: AppColors.primaryBlue),
            SizedBox(height: 15),
            Text('Belum ada riwayat perjalanan',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Riwayat akan tampil setelah perjalanan dilakukan.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.greyText)),
          ]),
        ),
      ),
    );
  }
}
