import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/person_avatar.dart';
import '../../../core/component/sub_page_app_bar.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/conversation_controller.dart';
import '../data/chat_api.dart';
import '../model/chat_models.dart';

/// Group members, add / remove (group admins or people allowed to manage members), rename and leave.
class GroupInfoScreen extends StatelessWidget {
  const GroupInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.arguments as ConversationController;
    return Obx(() {
      final chat = c.chat.value;
      final manage = chat.isGroupAdmin || c.me.canManageMembers;
      return Scaffold(
        appBar: SubPageAppBar(
          title: chat.name,
          subtitle: '${chat.members.length} members',
          actions: [if (manage) IconButton(tooltip: 'Rename', icon: const Icon(Icons.edit_outlined), onPressed: () => _rename(c))],
        ),
        body: ListView(
          children: [
            if (manage)
              ListTile(
                leading: const CircleAvatar(backgroundColor: AppColors.mint, child: Icon(Icons.person_add_alt_1_outlined, color: AppColors.primary)),
                title: const Text('Add members', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                onTap: () => Get.toNamed(Routes.addMembers, arguments: c),
              ),
            for (final m in chat.members)
              ListTile(
                leading: PersonAvatar(name: m.name, userId: m.userId, avatarKey: m.avatarKey, size: 44, dot: m.status.color),
                title: Text(m.userId == c.meId ? '${m.name} (you)' : m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(m.status.line(m.statusText)),
                trailing: m.isAdmin ? const Text('Group admin', style: TextStyle(color: AppColors.primary, fontSize: 12, fontWeight: FontWeight.w700)) : null,
                onLongPress: manage && m.userId != c.meId ? () => _remove(c, m) : null,
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Leave group', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
              onTap: () => _leave(c),
            ),
            if (manage)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Text('Press and hold a member to remove them.', style: TextStyle(color: AppColors.textMuted)),
              ),
          ],
        ),
      );
    });
  }

  Future<void> _rename(ConversationController c) async {
    final ctrl = TextEditingController(text: c.chat.value.name);
    final name = await Get.dialog<String>(AlertDialog(
      title: const Text('Rename group'),
      content: TextField(controller: ctrl, autofocus: true, textCapitalization: TextCapitalization.words),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('Cancel')),
        TextButton(onPressed: () => Get.back(result: ctrl.text.trim()), child: const Text('Save')),
      ],
    ));
    if (name == null || name.isEmpty) return;
    try {
      c.chat.value = await ChatApi.rename(c.id, name);
      c.list.refreshList();
    } on ApiException catch (e) {
      Get.snackbar('Not renamed', e.message);
    }
  }

  Future<void> _remove(ConversationController c, ChatMember m) async {
    final ok = await _confirm('Remove ${m.name}?', '${m.name} will no longer see new messages in this group.', 'Remove');
    if (!ok) return;
    try {
      await ChatApi.removeMember(c.id, m.userId);
      c.chat.value = await ChatApi.conversation(c.id);
    } on ApiException catch (e) {
      Get.snackbar('Not removed', e.message);
    }
  }

  Future<void> _leave(ConversationController c) async {
    final ok = await _confirm('Leave group?', 'You will stop getting messages from "${c.chat.value.name}".', 'Leave');
    if (!ok) return;
    try {
      await ChatApi.removeMember(c.id, c.meId);
      c.list.refreshList();
      Get.until((route) => route.settings.name == Routes.shell);
    } on ApiException catch (e) {
      Get.snackbar('Could not leave', e.message);
    }
  }

  Future<bool> _confirm(String title, String body, String action) async {
    final ok = await Get.dialog<bool>(AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
        TextButton(onPressed: () => Get.back(result: true), child: Text(action, style: const TextStyle(color: AppColors.danger))),
      ],
    ));
    return ok ?? false;
  }
}
