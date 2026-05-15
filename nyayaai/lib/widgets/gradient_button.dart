import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/app_theme.dart';

class GradientButton extends StatelessWidget {
  final String   label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool     isLoading;

  const GradientButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppTheme.primaryIndigo, Color(0xFF7C4DFF)],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(
            color: AppTheme.primaryIndigo.withOpacity(0.4),
            blurRadius: 12, offset: const Offset(0, 4),
          )],
        ),
        child: ElevatedButton.icon(
          onPressed: isLoading ? null : onPressed,
          icon: isLoading
              ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2),
                )
              : Icon(icon, size: 20),
          label: Text(isLoading ? 'Processing…' : label,
            style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shadowColor:     Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
    );
  }
}
