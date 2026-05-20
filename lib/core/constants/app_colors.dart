import 'package:flutter/material.dart';

/// Professional color palette — deep navy, indigo, slate with emerald/cyan accents.
class AppColors {
  AppColors._();

  // Primary
  static const Color navy = Color(0xFF0F172A);
  static const Color indigo = Color(0xFF4F46E5);
  static const Color indigoLight = Color(0xFF6366F1);
  static const Color slate = Color(0xFF64748B);
  static const Color slateLight = Color(0xFF94A3B8);

  // Accent
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldLight = Color(0xFF34D399);
  static const Color cyan = Color(0xFF06B6D4);
  static const Color softOrange = Color(0xFFF59E0B);

  // Light mode
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);

  // Dark mode
  static const Color darkBackground = Color(0xFF0B0F14);
  static const Color darkSurface = Color(0xFF151B23);
  static const Color darkCard = Color(0xFF1C2430);
  static const Color darkBorder = Color(0xFF2D3748);

  // Semantic
  static const Color error = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);
  static const Color success = Color(0xFF10B981);
  static const Color info = Color(0xFF06B6D4);
}
