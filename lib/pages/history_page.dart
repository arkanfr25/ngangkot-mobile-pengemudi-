import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../services/history_service.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  static const _months = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
  ];

  String _time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  String _day(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  // "HH:MM:SS" menjadi Duration
  Duration _parse(String text) {
    final p = text.split(':').map(int.parse).toList();
    return Duration(hours: p[0], minutes: p[1], seconds: p[2]);
  }

  String _readable(Duration d) {
    if (d.inHours > 0) return '${d.inHours} j ${d.inMinutes % 60} mnt';
    if (d.inMinutes > 0) return '${d.inMinutes} mnt ${d.inSeconds % 60} dtk';
    return '${d.inSeconds} dtk';
  }

  Widget _stat(IconData icon, String value, String label) {
    return Expanded(
      child: Column(children: [
        Icon(icon, color: Colors.white70),
        const SizedBox(height: 6),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.bold)),
        Text(label,
            style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ]),
    );
  }

  Widget _summary(List<Map<String, dynamic>> trips) {
    final total = trips.fold(
        Duration.zero, (sum, t) => sum + _parse(t['duration']));
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(children: [
        _stat(Icons.route, '${trips.length}', 'Total perjalanan'),
        _stat(Icons.timer_outlined, _readable(total), 'Total durasi'),
      ]),
    );
  }

  Widget _point(Color color, String label, DateTime time) {
    return Row(children: [
      Icon(Icons.circle, size: 10, color: color),
      const SizedBox(width: 10),
      Text(label, style: const TextStyle(color: AppColors.greyText)),
      const Spacer(),
      Text(_time(time),
          style: const TextStyle(
              color: AppColors.textDark, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _card(Map<String, dynamic> trip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: [
        Row(children: [
          const CircleAvatar(
            backgroundColor: AppColors.lightBlue,
            child: Icon(Icons.directions_bus, color: AppColors.primaryBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(trip['route'],
                  style: const TextStyle(
                      color: AppColors.textDark, fontWeight: FontWeight.bold)),
              Text(trip['plate'],
                  style: const TextStyle(
                      color: AppColors.greyText, fontSize: 12)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(_readable(_parse(trip['duration'])),
                style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
        const Divider(height: 24, color: AppColors.border),
        _point(AppColors.green, 'Mulai', DateTime.parse(trip['start'])),
        const SizedBox(height: 8),
        _point(AppColors.primaryBlue, 'Selesai', DateTime.parse(trip['end'])),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Perjalanan')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: HistoryService().getAll(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final trips = snapshot.data!;
          if (trips.isEmpty) {
            return const Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.history, size: 70, color: AppColors.primaryBlue),
                SizedBox(height: 12),
                Text('Belum ada riwayat perjalanan',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text('Mulai perjalanan pertama Anda dari Pelacakan GPS.',
                    style: TextStyle(color: AppColors.greyText)),
              ]),
            );
          }

          final items = <Widget>[_summary(trips)];
          String? lastDay;
          for (final trip in trips) {
            final day = _day(DateTime.parse(trip['start']));
            // Judul tanggal muncul sekali untuk tiap hari
            if (day != lastDay) {
              items.add(Padding(
                padding: const EdgeInsets.only(top: 20, bottom: 10),
                child: Text(day,
                    style: const TextStyle(
                        color: AppColors.navy, fontWeight: FontWeight.bold)),
              ));
              lastDay = day;
            }
            items.add(_card(trip));
          }
          return ListView(padding: const EdgeInsets.all(20), children: items);
        },
      ),
    );
  }
}