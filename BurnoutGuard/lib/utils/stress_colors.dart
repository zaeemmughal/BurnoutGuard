// lib/utils/stress_colors.dart
import 'package:flutter/material.dart';
import '../config/app_config.dart';

class StressColors {
  StressColors._();

  static const Color low = Color(0xFF4CAF50);
  static const Color moderate = Color(0xFFFF9800);
  static const Color high = Color(0xFFF44336);

  static const Color lowLight = Color(0xFFE8F5E9);
  static const Color moderateLight = Color(0xFFFFF3E0);
  static const Color highLight = Color(0xFFFFEBEE);

  /// Returns the color for a given stress score (0–100).
  static Color forScore(double score) {
    if (score <= AppConfig.lowThreshold) return low;
    if (score <= AppConfig.moderateThreshold) return moderate;
    return high;
  }

  /// Returns the light background color for a given stress score.
  static Color lightForScore(double score) {
    if (score <= AppConfig.lowThreshold) return lowLight;
    if (score <= AppConfig.moderateThreshold) return moderateLight;
    return highLight;
  }

  /// Returns the color for a named stress level string.
  static Color forLevel(String level) {
    switch (level.toLowerCase()) {
      case 'low':
        return low;
      case 'moderate':
        return moderate;
      case 'high':
        return high;
      default:
        return moderate;
    }
  }

  /// Returns the light background color for a named stress level string.
  static Color lightForLevel(String level) {
    switch (level.toLowerCase()) {
      case 'low':
        return lowLight;
      case 'moderate':
        return moderateLight;
      case 'high':
        return highLight;
      default:
        return moderateLight;
    }
  }

  /// Dynamic slider color based on a 0–1 fraction.
  /// [reverse]: if true, high fraction = green (better).
  static Color forSliderFraction(double fraction, {bool reverse = false}) {
    final f = reverse ? (1 - fraction) : fraction;
    if (f < 0.33) return low;
    if (f < 0.66) return moderate;
    return high;
  }
}
