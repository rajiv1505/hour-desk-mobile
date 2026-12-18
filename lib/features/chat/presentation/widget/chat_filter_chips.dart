import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../controller/chat_controller.dart';

/// All · Unread 3 · Groups.
class ChatFilterChips extends GetView<ChatController> {
  const ChatFilterChips({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final unread = controller.unreadChats;
      return SizedBox(
        height: 38,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          children: [
            _chip('All', ChatFilter.all),
            _chip(unread > 0 ? 'Unread  $unread' : 'Unread', ChatFilter.unread),
            _chip('Groups', ChatFilter.groups),
          ],
        ),
      );
    });
  }

  Widget _chip(String label, ChatFilter f) {
    final on = controller.filter.value == f;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: on ? AppColors.mint : AppColors.field,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => controller.filter.value = f,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              label,
              style: TextStyle(fontWeight: on ? FontWeight.w700 : FontWeight.w500, color: on ? AppColors.primary : AppColors.textMuted),
            ),
          ),
        ),
      ),
    );
  }
}
