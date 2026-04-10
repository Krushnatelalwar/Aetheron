import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const Color primary = Color(0xFF00D1FF);        // Vibrant Cyan
  static const Color secondary = Color(0xFF1E40AF);      // Royal Solapur Blue
  static const Color accentGreen = Color(0xFF00C853);    // Cyber Green
  static const Color alertRed = Color(0xFFFF1744);       // Alert Red
  static const Color warningYellow = Color(0xFFFFD600);  // Warning Gold

  // Backgrounds
  static const Color backgroundDark = Color(0xFF020817); // True Night
  static const Color backgroundLight = Color(0xFFF8FAFC); // Slate Light
  
  // Surfaces
  static const Color surfaceDark = Color(0xFF0F172A);    // Slate Dark Surface
  static const Color surfaceLight = Color(0xFFFFFFFF);   // Pure White Surface

  // Text
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);

  // Glassmorphism specific
  static Color glassBackgroundDark = const Color(0xFF1E293B).withOpacity(0.3);
  static Color glassBackgroundLight = Colors.white.withOpacity(0.7);
}
