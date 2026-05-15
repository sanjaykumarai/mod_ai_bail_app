import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';

class SectionHeader extends StatelessWidget {
  final String   title;
  final IconData icon;

  const SectionHeader({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.primaryIndigo.withOpacity(0.12),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppTheme.primaryIndigo, size: 18),
      ),
      const SizedBox(width: 10),
      Text(title, style: GoogleFonts.inter(
        fontSize: 16, fontWeight: FontWeight.w800)),
      const SizedBox(width: 8),
      Expanded(child: Divider(color: Colors.grey.withOpacity(0.3))),
    ]);
  }
}
