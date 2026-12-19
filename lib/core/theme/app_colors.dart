import 'package:flutter/material.dart';

/// Centralized muted rose color palette for the ToDo application.
abstract final class AppColors {
  static const Color primary = Color(0xFF69464C);
  static const Color secondary = Color(0xFFC89B9E);
  static const Color background = Color(0xFFF8F2F1);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFD5B78B);
  static const Color error = Color(0xFFB65C64);

  static const Color textPrimary = Color(0xFF302729);
  static const Color textSecondary = Color(0xFF817477);

  // Task priority indicator colors
  static const Color priorityLow = Color(0xFF527B5C);
  static const Color priorityMedium = Color(0xFF9A753D);
  static const Color priorityHigh = Color(0xFFB65C64);

  // Subtle surface and border helpers
  static const Color border = Color(0xFFE6DADA);
  static const Color onPrimary = Color(0xFFFFFFFF);
}
