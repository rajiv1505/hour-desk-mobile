import 'package:intl/intl.dart';

/// "AM" for "Alex Morgan", "M" for "Maya".
String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
}

bool sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

/// Chat list time: "10:42" today, "Yesterday", a weekday this week, otherwise a date.
String listTime(DateTime t, {DateTime? now}) {
  final today = now ?? DateTime.now();
  if (sameDay(t, today)) return DateFormat('HH:mm').format(t);
  if (sameDay(t, today.subtract(const Duration(days: 1)))) return 'Yesterday';
  if (today.difference(t).inDays < 7) return DateFormat('EEEE').format(t);
  return DateFormat('dd/MM/yy').format(t);
}

/// The grey chip between messages of different days.
String dayLabel(DateTime t, {DateTime? now}) {
  final today = now ?? DateTime.now();
  if (sameDay(t, today)) return 'Today';
  if (sameDay(t, today.subtract(const Duration(days: 1)))) return 'Yesterday';
  return DateFormat('d MMM yyyy').format(t);
}

String clockTime(DateTime t) => DateFormat('HH:mm').format(t);

/// "240 KB", "1.4 MB".
String fileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}

/// "PDF" for "plan.pdf".
String fileExtension(String name) {
  final dot = name.lastIndexOf('.');
  return dot < 0 || dot == name.length - 1 ? 'FILE' : name.substring(dot + 1).toUpperCase();
}
