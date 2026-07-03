import 'package:flutter/material.dart';
import 'package:eyad_engineer/theme/app_colors.dart';

class AppCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const AppCard({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white.withOpacity(0.05), // أو ممكن تخليها ثابتة لاحقًا
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: ListTile(
        leading: Icon(icon, color: iconColor, size: 30),

        title: Text(
          title,
          style: const TextStyle(
            color: Colors.white,   // ✅ بدل Colors.white
            fontWeight: FontWeight.bold,
          ),
        ),

        trailing: const Icon(
          Icons.arrow_forward_ios,
          color: Colors.white,
        ),

        onTap: onTap,
      ),
    );
  }
}