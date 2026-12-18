import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/component/person_avatar.dart';
import '../../../../core/routes/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../people/controller/people_controller.dart';
import '../../controller/chat_controller.dart';

/// The + button: a new group (when allowed) and the people I may message one-to-one.
class NewChatSheet extends StatelessWidget {
  const NewChatSheet({super.key});

  static void show() {
    Get.find<PeopleController>().load();
    Get.bottomSheet(const NewChatSheet(), isScrollControlled: true, backgroundColor: Colors.white);
  }

  @override
  Widget build(BuildContext context) {
    final chats = Get.find<ChatController>();
    final people = Get.find<PeopleController>();
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text('New chat', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            ),
            if (chats.me.value.canCreateGroup)
              ListTile(
                leading: const CircleAvatar(backgroundColor: AppColors.mint, child: Icon(Icons.group_add_outlined, color: AppColors.primary)),
                title: const Text('New group', style: TextStyle(fontWeight: FontWeight.w700)),
                onTap: () {
                  Get.back();
                  Get.toNamed(Routes.newGroup);
                },
              ),
            Expanded(
              child: Obx(() {
                final direct = people.people.where((p) => p.canDirect).toList();
                if (people.loading.value && direct.isEmpty) return const Center(child: CircularProgressIndicator());
                if (direct.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No one is open to one-to-one chat with you yet. Ask your System Admin.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
                  );
                }
                return ListView.builder(
                  itemCount: direct.length,
                  itemBuilder: (_, i) {
                    final p = direct[i];
                    return ListTile(
                      leading: PersonAvatar(name: p.name, userId: p.id, avatarKey: p.avatarKey, size: 44, dot: p.status.color),
                      title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(p.status.line(p.statusText)),
                      onTap: () => chats.openDirect(p),
                    );
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}
