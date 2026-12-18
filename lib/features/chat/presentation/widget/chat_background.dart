import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

/// The beige chat wallpaper with its light dot grid.
class ChatBackground extends StatelessWidget {
  const ChatBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _Dots(), child: child);
}

class _Dots extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.chatBackground);
    final dot = Paint()..color = AppColors.chatDots;
    const gap = 36.0;
    for (var y = 18.0; y < size.height; y += gap) {
      for (var x = 18.0; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.4, dot);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
