import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // # bagian konfigurasi palet warna utama tema Ocean Blue
  // Primary Colors (Tema Kelautan & Ikan)
  static const Color primaryDark = Color(0xFF0D4B56);
  static const Color secondaryTeal = Color(0xFF0F5C6A);
  
  // Ocean Blue (Pengganti mint green untuk tema ikan & laut)
  static const Color oceanBlue = Color(0xFF00B4D8);
  static const Color mintGreen = oceanBlue; // Alias kompatibilitas

  // Background & Surface
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF17343A);
  static const Color textSecondary = Color(0xFF718096);
  static const Color textLight = Color(0xFFA0AEC0);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // # bagian warna status dan gradient
  // Status (Dengan nuansa laut / ocean status)
  static const Color error = Color(0xFFE53E3E);
  static const Color errorLight = Color(0xFFFFF5F5);
  static const Color success = Color(0xFF0284C7);
  static const Color successLight = Color(0xFFE0F2FE);
  static const Color warning = Color(0xFFD69E2E);
  static const Color warningLight = Color(0xFFFFFFF0);
  static const Color info = Color(0xFF0077B6);
  static const Color infoLight = Color(0xFFE0F2FE);

  // Borders & Dividers
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFEDF2F7);

  // Shadows
  static const Color shadow = Color(0x1A000000);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryDark, secondaryTeal],
  );

  static const LinearGradient oceanGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
  );

  static const LinearGradient mintGradient = oceanGradient;
}
