import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary Brand Colors
  static const Color primary = Color(0xFF4F46E5);       // Indigo 600
  static const Color primaryLight = Color(0xFF6366F1);  // Indigo 500
  static const Color primaryDark = Color(0xFF3730A3);   // Indigo 800
  static const Color primaryContainer = Color(0xFFEEF2FF);

  // Secondary Accent
  static const Color accent = Color(0xFF0EA5E9);        // Sky 500
  static const Color accentLight = Color(0xFFE0F2FE);

  // Financial Status Colors
  static const Color success = Color(0xFF10B981);       // Emerald 500 (Income / Paid)
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color danger = Color(0xFFF43F5E);        // Rose 500 (Expense / Failed)
  static const Color dangerLight = Color(0xFFFFE4E6);
  static const Color warning = Color(0xFFF59E0B);       // Amber 500 (Pending / Due)
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color info = Color(0xFF3B82F6);          // Blue 500
  static const Color infoLight = Color(0xFFDBEAFE);

  // Neutral Colors (Light Theme)
  static const Color background = Color(0xFFF8FAFC);    // Slate 50
  static const Color surface = Color(0xFFFFFFFF);       // White
  static const Color surfaceVariant = Color(0xFFF1F5F9);// Slate 100
  static const Color border = Color(0xFFE2E8F0);        // Slate 200

  // Text Colors
  static const Color textPrimary = Color(0xFF0F172A);   // Slate 900
  static const Color textSecondary = Color(0xFF475569); // Slate 600
  static const Color textMuted = Color(0xFF94A3B8);     // Slate 400
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // Dark Theme Surfaces
  static const Color darkBackground = Color(0xFF0F172A);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkBorder = Color(0xFF334155);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF059669), Color(0xFF10B981)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
