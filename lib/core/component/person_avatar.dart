import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../utils/format.dart';
import 'auth_image.dart';

/// A round avatar: the person's picture when they have one, otherwise their initials on a soft colour.
/// [dot] adds the availability dot in the corner.
class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.name, this.userId, this.avatarKey, this.size = 48, this.dot});

  final String name;
  final String? userId;
  final String? avatarKey;
  final double size;
  final Color? dot;

  @override
  Widget build(BuildContext context) {
    final initials = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.tintFor(userId ?? name), shape: BoxShape.circle),
      child: Text(
        initialsOf(name),
        style: TextStyle(fontSize: size * 0.34, fontWeight: FontWeight.w700, color: AppColors.text),
      ),
    );
    final face = userId != null && avatarKey != null
        ? ClipOval(child: AuthImage(path: 'chat/profile/avatar/$userId?v=$avatarKey', width: size, height: size, fallback: initials))
        : initials;
    if (dot == null) return face;
    final d = size * 0.28;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          face,
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: d,
              height: d,
              decoration: BoxDecoration(color: dot, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
            ),
          ),
        ],
      ),
    );
  }
}
