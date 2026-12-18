import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../chat/controller/chat_controller.dart';
import '../../chat/presentation/chats_screen.dart';
import '../../people/presentation/people_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../controller/shell_controller.dart';

class MainShell extends GetView<ShellController> {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    registerShellServices();
    final chats = Get.find<ChatController>();
    return Obx(() => Scaffold(
          body: IndexedStack(
            index: controller.tab.value,
            children: const [ChatsScreen(), PeopleScreen(), ProfileScreen()],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.tab.value,
            onDestinationSelected: controller.go,
            destinations: [
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: chats.unreadChats > 0,
                  label: Text('${chats.unreadChats}'),
                  child: const Icon(Icons.chat_bubble_outline),
                ),
                selectedIcon: const Icon(Icons.chat_bubble),
                label: 'Chats',
              ),
              const NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'People'),
              const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
            ],
          ),
        ));
  }
}
