import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/sub_page_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/profile_controller.dart';

/// Sound and vibration for new messages while the app is open.
class NotificationsScreen extends GetView<ProfileController> {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Notifications', subtitle: 'New message alerts'),
      body: Obx(() => ListView(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 32),
            children: [
              SwitchListTile(
                value: controller.sound.value,
                onChanged: controller.setSound,
                title: const Text('Sound', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Play a sound when a message arrives'),
              ),
              SwitchListTile(
                value: controller.vibrate.value,
                onChanged: controller.setVibrate,
                title: const Text('Vibrate', style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: const Text('Vibrate when a message arrives'),
              ),
              const SizedBox(height: 16),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.mintSoft, borderRadius: BorderRadius.circular(16)),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primary),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Alerts work while Hours Desk Chat is open. Alerts when the app is closed are not available yet; '
                        'the unread count shows everything you missed when you come back.',
                        style: TextStyle(color: AppColors.text, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          )),
    );
  }
}
