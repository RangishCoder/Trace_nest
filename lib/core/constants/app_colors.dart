import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
//  AppColors – Flat solid palette, zero gradients
// ─────────────────────────────────────────────
class AppColors {
  AppColors._();

  // Backgrounds (one solid colour per screen)
  static const Color bgHome = Color(0xFFFFF176);       // Sunshine Yellow
  static const Color bgModules = Color(0xFFB3E5FC);    // Light Blue
  static const Color bgLessons = Color(0xFFC8E6C9);    // Light Green
  static const Color bgIntro = Color(0xFFFFCCBC);      // Light Orange
  static const Color bgTracing = Color(0xFFE3F2FD);    // Sky Blue
  static const Color bgWriting = Color(0xFFE8F5E9);    // Mint Green
  static const Color bgResult = Color(0xFFFBE9E7);     // Peach
  static const Color bgProgress = Color(0xFFF3E5F5);   // Lavender
  static const Color bgSettings = Color(0xFFFFFDE7);   // Light Amber

  // Buttons
  static const Color btnPrimary = Color(0xFFFF5252);   // Coral Red
  static const Color btnSecondary = Color(0xFF448AFF); // Cobalt Blue
  static const Color btnSuccess = Color(0xFF66BB6A);   // Green
  static const Color btnWarning = Color(0xFFFFB300);   // Amber

  // Accent
  static const Color accentStar = Color(0xFFFFD740);   // Gold
  static const Color accentPurple = Color(0xFFBA68C8); // Purple
  static const Color accentCoral = Color(0xFFFF7043);  // Deep Orange

  // Surfaces
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color cardYellow = Color(0xFFFFF9C4);
  static const Color cardBlue = Color(0xFFE1F5FE);
  static const Color cardGreen = Color(0xFFF1F8E9);
  static const Color cardPink = Color(0xFFFCE4EC);

  // Text
  static const Color textPrimary = Color(0xFF212121);
  static const Color textSecondary = Color(0xFF616161);
  static const Color textLight = Color(0xFF9E9E9E);
  static const Color textOnDark = Color(0xFFFFFFFF);

  // Border / Shadow (solid, no blur gradients)
  static const Color borderRed = Color(0xFFE53935);
  static const Color borderBlue = Color(0xFF1976D2);
  static const Color borderGreen = Color(0xFF388E3C);
  static const Color borderAmber = Color(0xFFF57F17);
  static const Color borderPurple = Color(0xFF7B1FA2);

  // Tracing canvas
  static const Color traceGuide = Color(0xFFBDBDBD);
  static const Color traceCompleted = Color(0xFF42A5F5);
  static const Color traceFinger = Color(0xFF1565C0);
  static const Color traceDot = Color(0xFFE0E0E0);
  static const Color traceCanvas = Color(0xFFFFFFFF);
  static const Color traceStrokeDone = Color(0xFF4CAF50);

  // Locked / disabled
  static const Color locked = Color(0xFF9E9E9E);
  static const Color lockedBg = Color(0xFFEEEEEE);

  // Module colours (one per module card)
  static const List<Color> moduleColors = [
    Color(0xFFFF8A65), // Uyir – warm orange
    Color(0xFF81C784), // Mei – green
    Color(0xFF64B5F6), // Uyirmei – blue
    Color(0xFFBA68C8), // Words – purple
    Color(0xFFFFD54F), // Sentences – yellow
  ];

  static const List<Color> moduleBorders = [
    Color(0xFFE64A19),
    Color(0xFF2E7D32),
    Color(0xFF0D47A1),
    Color(0xFF6A1B9A),
    Color(0xFFF57F17),
  ];
}
