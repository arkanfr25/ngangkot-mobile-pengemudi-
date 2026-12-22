import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../models/fleet_model.dart';
import '../services/fleet_service.dart';

class FleetPage extends StatefulWidget {
  const FleetPage({super.key});

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage> {
  final service = FleetService();
  List<FleetModel> fleets = [];
  int? selectedId;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _error(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e'.replaceFirst('Exception: ', ''))));
  }

  Future<void> _load() async {
    try {
      final list = await service.getFleets();
      final saved = await service.getSelectedFleet();
      final match = list.where((f) => f.id == saved?.id).toList();
      // Samakan pilihan tersimpan dengan data server
      if (match.isEmpty) {
        await service.clearSelectedFleet();
      } else {
        await service.saveSelectedFleet(match.first);
      }
      if (!mounted) return;
      setState(() {
        fleets = list;
        selectedId = match.isEmpty ? null : match.first.id;
      });
    } catch (e) {
      _error(e);
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _form([FleetModel? fleet]) async {
    try {
      final trayeks = await service.getTrayeks();
      if (!mounted) return;
      var plate = fleet?.plateNumber ?? '';
      int? trayekId = fleet?.trayekId;

      final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: Text(fleet == null ? 'Tambah armada' : 'Edit armada'),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              initialValue: plate,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(labelText: 'Plat nomor'),
              onChanged: (v) => plate = v,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: trayekId,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Trayek'),
              items: [
                for (final t in trayeks)
                  DropdownMenuItem<int>(
                    value: t['id'] as int,
                    child: Text(t['nama_trayek'],
                        overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (v) => trayekId = v,
            ),
          ]),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dialog, false),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () => Navigator.pop(dialog, true),
                child: const Text('Simpan')),
          ],
        ),
      );

      if (ok != true) return;
      if (plate.trim().isEmpty || trayekId == null) {
        _error('Plat nomor dan trayek wajib diisi.');
        return;
      }
      await service.saveFleet(plate.trim().toUpperCase(), trayekId!,
          id: fleet?.id);
      await _load();
    } catch (e) {
      _error(e);
    }
  }

  Future<void> _delete(FleetModel fleet) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Hapus ${fleet.plateNumber}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await service.deleteFleet(fleet.id);
      await _load();
    } catch (e) {
      _error(e);
    }
  }

  Future<void> _confirm() async {
    final fleet = fleets.firstWhere((f) => f.id == selectedId);
    await service.saveSelectedFleet(fleet);
    if (mounted) Navigator.pop(context, true);
  }

  Widget _card(FleetModel fleet) {
    final selected = fleet.id == selectedId;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: selected ? AppColors.lightBlue : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
            color: selected ? AppColors.primaryBlue : AppColors.border),
      ),
      child: ListTile(
        onTap: () => setState(() => selectedId = fleet.id),
        leading: Icon(Icons.directions_bus,
            color: selected ? AppColors.primaryBlue : AppColors.greyText),
        title: Text(fleet.plateNumber,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('Trayek: ${fleet.routeName}'),
        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
          IconButton(
              onPressed: () => _form(fleet),
              icon: const Icon(Icons.edit_outlined,
                  color: AppColors.primaryBlue)),
          IconButton(
              onPressed: () => _delete(fleet),
              icon:
                  const Icon(Icons.delete_outline, color: Colors.redAccent)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Armada Saya')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 90),
              children: [
                const Text('Pilih angkot yang akan dioperasikan hari ini.',
                    style: TextStyle(color: AppColors.greyText)),
                const SizedBox(height: 16),
                if (fleets.isEmpty)
                  const Text('Belum ada armada. Tekan Tambah.'),
                ...fleets.map(_card),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: selectedId == null ? null : _confirm,
                  icon: const Icon(Icons.check),
                  label: const Text('Konfirmasi Armada'),
                ),
              ],
            ),
    );
  }
}