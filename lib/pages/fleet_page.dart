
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
  final FleetService fleetService = FleetService();

  FleetModel? selectedFleet;
  FleetModel? confirmedFleet;

  bool isLoading = true;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadSelectedFleet();
  }

  bool isSameFleet(FleetModel? first, FleetModel second) {
    return first?.plateNumber == second.plateNumber &&
        first?.routeName == second.routeName;
  }

  Future<void> loadSelectedFleet() async {
    FleetModel? savedFleet;

    try {
      savedFleet = await fleetService.getSelectedFleet();
    } catch (_) {
      savedFleet = null;
    }

    if (!mounted) return;

    FleetModel? matchedFleet;

    for (final fleet in availableFleets) {
      if (isSameFleet(savedFleet, fleet)) {
        matchedFleet = fleet;
        break;
      }
    }

    setState(() {
      confirmedFleet = matchedFleet;

      selectedFleet = matchedFleet ??
          (availableFleets.isNotEmpty
              ? availableFleets.first
              : null);

      isLoading = false;
    });
  }

  // Placeholder untuk fitur CRUD armada.
  void showPlaceholder(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Fitur $feature belum tersedia.',
        ),
      ),
    );
  }

  Future<void> confirmFleet() async {
    final fleet = selectedFleet;

    if (fleet == null || isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      await fleetService.saveSelectedFleet(fleet);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan armada: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  Widget buildFleetCard(FleetModel fleet) {
    final selected = isSameFleet(selectedFleet, fleet);
    final confirmed = isSameFleet(confirmedFleet, fleet);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: selected
          ? AppColors.lightBlue
          : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: selected
              ? AppColors.primaryBlue
              : AppColors.border,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: isSaving
            ? null
            : () {
                setState(() {
                  selectedFleet = fleet;
                });
              },
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 16,
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
                color: selected
                    ? AppColors.primaryBlue
                    : AppColors.greyText,
                size: 23,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      fleet.routeName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      fleet.plateNumber,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.greyText,
                      ),
                    ),

                    if (confirmed) ...[
                      const SizedBox(height: 8),

                      const Row(
                        children: [
                          Icon(
                            Icons.check_circle,
                            size: 13,
                            color: AppColors.green,
                          ),
                          SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              'Terkonfirmasi',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Edit armada',
                onPressed: isSaving
                    ? null
                    : () => showPlaceholder('edit armada'),
                icon: const Icon(
                  Icons.edit_outlined,
                  color: AppColors.primaryBlue,
                  size: 20,
                ),
              ),

              IconButton(
                tooltip: 'Hapus armada',
                onPressed: isSaving
                    ? null
                    : () => showPlaceholder('hapus armada'),
                icon: const Icon(
                  Icons.delete_outline,
                  color: Colors.redAccent,
                  size: 21,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Armada & Trayek'),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Kelola dan pilih kendaraan yang akan dioperasikan.',
                  style: TextStyle(
                    color: AppColors.greyText,
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Daftar armada',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    ElevatedButton.icon(
                      onPressed: isSaving
                          ? null
                          : () => showPlaceholder(
                                'tambah armada',
                              ),
                      icon: const Icon(
                        Icons.add,
                        size: 18,
                      ),
                      label: const Text('Tambah armada'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppColors.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                ...availableFleets.map(buildFleetCard),

                const SizedBox(height: 16),

                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed:
                        selectedFleet == null || isSaving
                            ? null
                            : confirmFleet,
                    icon: isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.check),
                    label: Text(
                      isSaving
                          ? 'Menyimpan...'
                          : 'Konfirmasi Armada',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          AppColors.primaryBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Armada yang dikonfirmasi akan digunakan '
                  'saat pelacakan GPS.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.greyText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
    );
  }
}