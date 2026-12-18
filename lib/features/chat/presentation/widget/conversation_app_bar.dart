import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/component/person_avatar.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../controller/conversation_controller.dart';

/// Back arrow, avatar, name and "Maya, Arjun, Priya + 5" (group) or the person's availability (one-to-one).
class ConversationAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ConversationAppBar({super.key, required this.controller});
  final ConversationController controller;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final chat = controller.chat.value;
      final other = chat.other(controller.meId);
      final subtitle = chat.isGroup ? chat.memberLine(controller.meId) : (other == null ? '' : other.status.line(other.statusText));
      return AppBar(
        toolbarHeight: 68,
        titleSpacing: 0,
        leading: IconButton(tooltip: 'Back', icon: const Icon(Icons.arrow_back), onPressed: Get.back),
        title: InkWell(
          onTap: chat.isGroup ? () => Get.toNamed(Routes.groupInfo, arguments: controller) : null,
          child: Row(
            children: [
              PersonAvatar(name: chat.name, userId: other?.userId ?? chat.id, avatarKey: other?.avatarKey, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(chat.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w400)),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          if (chat.isGroup)
            IconButton(tooltip: 'Group info', icon: const Icon(Icons.more_vert), onPressed: () => Get.toNamed(Routes.groupInfo, arguments: controller)),
        ],
      );
    });
  }
}
