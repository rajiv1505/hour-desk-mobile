import 'package:get/get.dart';
import '../../chat/controller/chat_controller.dart';
import '../../people/controller/people_controller.dart';
import '../../profile/controller/profile_controller.dart';

/// Which bottom tab is open: Chats, People or Profile.
class ShellController extends GetxController {
  final tab = 0.obs;
  void go(int index) => tab.value = index;
}

/// Everything the three tabs share. Called when the main screen is built; calling it again changes nothing.
void registerShellServices() {
  if (!Get.isRegistered<ShellController>()) Get.put<ShellController>(ShellController());
  if (!Get.isRegistered<ChatController>()) Get.put<ChatController>(ChatController());
  if (!Get.isRegistered<PeopleController>()) Get.put<PeopleController>(PeopleController());
  if (!Get.isRegistered<ProfileController>()) Get.put<ProfileController>(ProfileController());
}
