import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// "Today" / "Yesterday" / "3 Dec 2026" between messages.
class DayChip extends StatelessWidget {
  const DayChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        decoration: BoxDecoration(color: AppColors.mintSoft, borderRadius: BorderRadius.circular(10)),
        child: Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.textMuted)),
      ),
    );
  }
}
