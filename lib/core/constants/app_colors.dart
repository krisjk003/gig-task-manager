import 'package:flutter/material.dart';

/// Centralized color palette for Gig Task Manager.
/// Inspired by professional productivity apps like Todoist & TickTick.
class AppColors {
  AppColors._();

  // --- Brand ---
  static const Color primary = Color(0xFF5B67F1);
  static const Color primaryLight = Color(0xFF8B95F5);
  static const Color primaryDark = Color(0xFF3D4AC9);
  static const Color primaryContainer = Color(0xFFEEF0FD);

  // --- Backgrounds ---
  static const Color background = Color(0xFFF8F9FC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF1F3F9);

  // --- Text ---
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // --- Priority ---
  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color priorityHighBg = Color(0xFFFEE2E2);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityMediumBg = Color(0xFFFEF3C7);
  static const Color priorityLow = Color(0xFF10B981);
  static const Color priorityLowBg = Color(0xFFD1FAE5);

  // --- Status ---
  static const Color success = Color(0xFF10B981);
  static const Color successBg = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoBg = Color(0xFFDBEAFE);

  // --- Borders & Dividers ---
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFF3F4F6);

  // --- Shadows ---
  static const Color shadow = Color(0x0A000000);
  static const Color shadowMedium = Color(0x14000000);
}
