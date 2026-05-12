import 'package:flutter/material.dart';

class AccessibilityService {
  static bool largeText = false;

  static bool highContrast = false;

  static bool colorBlindMode = false;

  // Ajusta tamaños de texto según preferencias de accesibilidad
  static double getTitleSize() {
    return largeText ? 34 : 28;
  }

  static double getSubtitleSize() {
    return largeText ? 22 : 18;
  }

  static double getButtonTextSize() {
    return largeText ? 24 : 20;
  }

  static double getBodyTextSize() {
    return largeText ? 20 : 16;
  }

  static Color getBackgroundColor() {
    if (highContrast) {
      return Colors.black;
    }

    return const Color(0xFFF5F7FA);
  }

  static Color getTextColor() {
    if (highContrast) {
      return Colors.white;
    }

    return Colors.black87;
  }

  static Color getSubtitleColor() {
    if (highContrast) {
      return Colors.white70;
    }

    return Colors.black54;
  }

  static Color getPrimaryColor() {
    if (colorBlindMode) {
      return Colors.blue;
    }

    return Colors.indigo;
  }

  static Color getEmergencyColor() {
    if (colorBlindMode) {
      return Colors.deepOrange;
    }
    return Colors.redAccent;
  }

  static Color getMedicationColor() {
    if (colorBlindMode) {
      return Colors.teal;
    }

    return Colors.green;
  }

  static Color getFamilyColor() {
    if (colorBlindMode) {
      return Colors.brown;
    }

    return Colors.orange;
  }

  static Color getGamesColor() {
    if (colorBlindMode) {
      return Colors.cyan;
    }

    return Colors.purple;
  }
}
