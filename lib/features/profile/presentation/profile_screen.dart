import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/menu_tile.dart';
import '../../../core/component/person_avatar.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controller/auth_controller.dart';
import '../controller/profile_controller.dart';
import 'widget/status_card.dart';

/// 06 Profile: picture, name, availability and the profile pages.
class ProfileScreen extends GetView<ProfileController> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Text('Profile', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      ),
      body: RefreshIndicator(
        onRefresh: controller.load,
        child: Obx(() {
          final p = controller.profile.value;
          final job = p?.employee?.jobTitle;
          final dept = p?.employee?.department;
          final line = [if (job != null) job, if (dept != null) dept].join(' · ');
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Center(
                child: GestureDetector(
                  onTap: () => Get.toNamed(Routes.editProfile),
                  child: Stack(
                    children: [
                      PersonAvatar(name: controller.name, userId: p?.userId ?? auth.userId, avatarKey: p?.avatarKey, size: 104),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                          child: const Icon(Icons.edit, color: Colors.white, size: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(controller.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(line.isEmpty ? (p?.email ?? auth.email) : line, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 20),
              StatusCard(status: controller.status, statusText: p?.statusText, onTap: () => Get.toNamed(Routes.availability)),
              const SizedBox(height: 12),
              MenuTile(icon: Icons.person_outline, title: 'Edit profile', subtitle: 'Photo and status line', onTap: () => Get.toNamed(Routes.editProfile)),
              MenuTile(icon: Icons.badge_outlined, title: 'Employee information', subtitle: 'Designation, department, manager', onTap: () => Get.toNamed(Routes.employeeInfo)),
              MenuTile(icon: Icons.notifications_none, title: 'Notifications', subtitle: 'Sound and vibration', onTap: () => Get.toNamed(Routes.notifications)),
              MenuTile(icon: Icons.phone_android, title: 'Get the mobile app', subtitle: 'Android and iPhone', onTap: () => Get.toNamed(Routes.getApp)),
              const Divider(height: 24),
              MenuTile(icon: Icons.logout, title: 'Log out', color: AppColors.danger, trailing: const SizedBox.shrink(), onTap: () => _confirmLogout(auth)),
            ],
          );
        }),
      ),
    );
  }

  void _confirmLogout(AuthController auth) {
    Get.dialog(AlertDialog(
      title: const Text('Log out?'),
      content: const Text('You will stop getting messages on this phone until you sign in again.'),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            Get.back();
            auth.logout();
          },
          child: const Text('Log out', style: TextStyle(color: AppColors.danger)),
        ),
      ],
    ));
  }
}
