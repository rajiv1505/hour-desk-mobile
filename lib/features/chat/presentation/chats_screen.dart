import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/empty_state.dart';
import '../../../core/component/search_field.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../auth/controller/auth_controller.dart';
import '../controller/chat_controller.dart';
import 'widget/chat_filter_chips.dart';
import 'widget/conversation_tile.dart';
import 'widget/new_chat_sheet.dart';

/// 01 Chats: search, All / Unread / Groups, the list and the + button.
class ChatsScreen extends GetView<ChatController> {
  const ChatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Text('Hours Desk', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Get the app',
            icon: const Icon(Icons.file_download_outlined, color: AppColors.primary),
            onPressed: () => Get.toNamed(Routes.getApp),
          ),
          PopupMenuButton<String>(
            tooltip: 'More',
            onSelected: (v) {
              if (v == 'group') Get.toNamed(Routes.newGroup);
              if (v == 'refresh') controller.load();
              if (v == 'logout') Get.find<AuthController>().logout();
            },
            itemBuilder: (_) => [
              if (controller.me.value.canCreateGroup) const PopupMenuItem(value: 'group', child: Text('New group')),
              const PopupMenuItem(value: 'refresh', child: Text('Refresh')),
              const PopupMenuItem(value: 'logout', child: Text('Log out')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New chat',
        onPressed: () => NewChatSheet.show(),
        child: const Icon(Icons.add, size: 28),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: SearchField(hint: 'Search chats', onChanged: (v) => controller.query.value = v),
          ),
          const ChatFilterChips(),
          const SizedBox(height: 6),
          Expanded(child: Obx(_list)),
        ],
      ),
    );
  }

  Widget _list() {
    if (controller.loading.value) return const Center(child: CircularProgressIndicator());
    final error = controller.error.value;
    if (error != null && controller.conversations.isEmpty) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Chats could not be loaded',
        message: error,
        action: OutlinedButton(onPressed: controller.load, child: const Text('Try again')),
      );
    }
    final rows = controller.visible;
    if (rows.isEmpty) {
      final searching = controller.query.value.isNotEmpty || controller.filter.value != ChatFilter.all;
      return EmptyState(
        icon: Icons.chat_bubble_outline,
        title: searching ? 'No chats match' : 'No chats yet',
        message: searching ? null : 'Tap + to start a chat, or wait for someone to add you to a group.',
      );
    }
    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView.separated(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: rows.length,
        separatorBuilder: (_, _) => const Divider(indent: 82),
        itemBuilder: (_, i) => ConversationTile(chat: rows[i], meId: controller.meId, onTap: () => controller.open(rows[i])),
      ),
    );
  }
}
