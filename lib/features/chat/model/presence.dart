import 'package:flutter/material.dart';

/// Availability shown to coworkers (server values ONLINE, AWAY, BUSY, DND, WFH, OFFLINE).
enum Presence {
  online('ONLINE', 'Available', 'Ready to chat', Color(0xFF1E9E63)),
  away('AWAY', 'Away', 'Stepped away for now', Color(0xFFD08A1A)),
  busy('BUSY', 'Busy', 'Working with limited availability', Color(0xFFD0562C)),
  dnd('DND', 'Do Not Disturb', 'Prefer not to be interrupted', Color(0xFFCC4B5E)),
  wfh('WFH', 'Work from Home', 'Working remotely today', Color(0xFF138A8A)),
  offline('OFFLINE', 'Offline', 'Appear offline', Color(0xFF7A807D));

  const Presence(this.code, this.label, this.hint, this.color);
  final String code;
  final String label;
  final String hint;
  final Color color;

  static Presence of(dynamic code) => Presence.values.firstWhere((p) => p.code == code, orElse: () => Presence.online);

  /// "Busy · In a meeting".
  String line(String? statusText) => (statusText ?? '').isEmpty ? label : '$label · $statusText';
}
