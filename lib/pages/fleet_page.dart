
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/route_model.dart';
import '../widgets/primary_button.dart';

class FleetPage extends StatefulWidget {
  const FleetPage({super.key});

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage> {
  String selected = availableRoutes.first.name;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Armada & Trayek'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Pilih kendaraan dan jalur operasional',
            style: TextStyle(color: AppColors.greyText),
          ),

          const SizedBox(height: 22),

          const Text(
            'Armada tersedia',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.lightBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Row(
              children: [
                CircleAvatar(
                  child: Icon(Icons.directions_bus),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'D 12 AB',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Angkot • Status tersedia',
                        style: TextStyle(
                          color: AppColors.greyText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                CircleAvatar(
                  radius: 6,
                  backgroundColor: AppColors.green,
                ),
              ],
            ),
          ),

          const SizedBox(height: 25),

          const Text(
            'Pilih trayek',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          RadioGroup<String>(
            groupValue: selected,
            onChanged: (value) {
              if (value != null) {
                setState(() {
                  selected = value;
                });
              }
            },
            child: Column(
              children: availableRoutes.map((route) {
                final active = selected == route.name;

                return Card(
                  elevation: 0,
                  color: active
                      ? AppColors.lightBlue
                      : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                    side: BorderSide(
                      color: active
                          ? AppColors.primaryBlue
                          : AppColors.border,
                    ),
                  ),
                  child: RadioListTile<String>(
                    value: route.name,
                    activeColor: AppColors.primaryBlue,
                    title: Text(
                      route.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(route.description),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 18),

          PrimaryButton(
            title: 'Konfirmasi Armada & Trayek',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Trayek $selected dipilih.',
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
