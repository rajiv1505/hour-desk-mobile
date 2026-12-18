import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/empty_state.dart';
import '../../../core/component/person_avatar.dart';
import '../../../core/component/search_field.dart';
import '../../../core/theme/app_colors.dart';
import '../../chat/controller/chat_controller.dart';
import '../controller/people_controller.dart';

/// 05 People: search coworkers and see who is available.
class PeopleScreen extends GetView<PeopleController> {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chats = Get.find<ChatController>();
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: const Text('People', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchField(hint: 'Search people', onChanged: (v) => controller.query.value = v),
          ),
          Expanded(
            child: Obx(() {
              if (controller.loading.value && controller.people.isEmpty) return const Center(child: CircularProgressIndicator());
              final error = controller.error.value;
              if (error != null && controller.people.isEmpty) {
                return EmptyState(
                  icon: Icons.cloud_off_outlined,
                  title: 'People could not be loaded',
                  message: error,
                  action: OutlinedButton(onPressed: controller.load, child: const Text('Try again')),
                );
              }
              final rows = controller.visible;
              if (rows.isEmpty) return const EmptyState(icon: Icons.people_outline, title: 'No one found');
              return RefreshIndicator(
                onRefresh: controller.load,
                child: ListView.separated(
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const Divider(indent: 82),
                  itemBuilder: (_, i) {
                    final p = rows[i];
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: PersonAvatar(name: p.name, userId: p.id, avatarKey: p.avatarKey, size: 52, dot: p.status.color),
                      title: Text(p.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      subtitle: Text(p.status.line(p.statusText), style: TextStyle(color: p.status.color, fontWeight: FontWeight.w500)),
                      trailing: p.canDirect ? const Icon(Icons.chat_bubble_outline, color: AppColors.primary) : null,
                      onTap: () => chats.openDirect(p),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}
