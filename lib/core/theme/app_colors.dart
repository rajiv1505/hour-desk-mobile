import 'package:flutter/material.dart';

/// The Figma palette (Hours Desk Chat, WhatsApp-style).
class AppColors {
  AppColors._();

  static const primary = Color(0xFF0B7A53);
  static const primaryDark = Color(0xFF07603F);
  static const mint = Color(0xFFDDF1E6);
  static const mintSoft = Color(0xFFEAF5EE);
  static const text = Color(0xFF14231C);
  static const textMuted = Color(0xFF5E6B65);
  static const border = Color(0xFFE3E8E5);
  static const field = Color(0xFFEEF3EF);
  static const surface = Colors.white;

  static const chatBackground = Color(0xFFF1ECE2);
  static const chatDots = Color(0xFFD9D1C1);
  static const bubbleIn = Colors.white;
  static const bubbleOut = Color(0xFFD9F4DF);
  static const readTick = Color(0xFF3B82F6);
  static const danger = Color(0xFFC6383B);

  /// Soft backgrounds for initials avatars, picked from the name so a person keeps one colour.
  static const avatarTints = [
    Color(0xFFDDF1E6),
    Color(0xFFEFE3F7),
    Color(0xFFF7E8D8),
    Color(0xFFF9E0E3),
    Color(0xFFFDE8D5),
    Color(0xFFDEEAF5),
    Color(0xFFDCEBE5),
  ];

  static Color tintFor(String seed) {
    var hash = 0;
    for (final c in seed.codeUnits) {
      hash = (hash * 31 + c) & 0x7fffffff;
    }
    return avatarTints[hash % avatarTints.length];
  }
}
