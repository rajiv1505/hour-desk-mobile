import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// The green tile with the chat bubble (same mark as the launcher icon).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 88});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(size * 0.24)),
      child: Icon(Icons.chat_bubble_outline_rounded, color: Colors.white, size: size * 0.5),
    );
  }
}
