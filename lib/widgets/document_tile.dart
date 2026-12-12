import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class DocumentTile extends StatelessWidget {
  final String title;
  final String status;
  final Color statusColor;
  final VoidCallback onTap;

  const DocumentTile({
    super.key,
    required this.title,
    required this.status,
    required this.statusColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(status, style: TextStyle(color: statusColor, fontSize: 12)),
      trailing: const Icon(Icons.upload_file, color: AppColors.primaryBlue),
      onTap: onTap,
    );
  }
}
