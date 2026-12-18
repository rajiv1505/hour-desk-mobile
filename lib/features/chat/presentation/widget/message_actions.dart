import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../controller/conversation_controller.dart';
import '../../model/chat_models.dart';

/// Long-press on a message: Reply, Copy, Edit, Delete.
class MessageActions {
  MessageActions._();

  static void show(ConversationController c, ChatMessage m) {
    if (m.system || m.deleted) return;
    final editable = c.canEdit(m);
    Get.bottomSheet(
      SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.reply, color: AppColors.primary),
              title: const Text('Reply'),
              onTap: () {
                Get.back();
                c.startReply(m);
              },
            ),
            if (m.body.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.copy, color: AppColors.primary),
                title: const Text('Copy text'),
                onTap: () {
                  Get.back();
                  Clipboard.setData(ClipboardData(text: m.body));
                },
              ),
            if (editable && m.body.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: AppColors.primary),
                title: const Text('Edit'),
                onTap: () {
                  Get.back();
                  c.startEdit(m);
                },
              ),
            if (editable)
              ListTile(
                leading: const Icon(Icons.delete_outline, color: AppColors.danger),
                title: const Text('Delete', style: TextStyle(color: AppColors.danger)),
                onTap: () {
                  Get.back();
                  _confirmDelete(c, m);
                },
              ),
          ],
        ),
      ),
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    );
  }

  static void _confirmDelete(ConversationController c, ChatMessage m) {
    Get.dialog(AlertDialog(
      title: const Text('Delete message?'),
      content: const Text('Everyone in the chat will see "This message was deleted".'),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        TextButton(
          onPressed: () {
            Get.back();
            c.deleteMessage(m);
          },
          child: const Text('Delete', style: TextStyle(color: AppColors.danger)),
        ),
      ],
    ));
  }
}
