import 'package:get/get.dart';

/// Which bottom tab is open: Chats, People or Profile.
class ShellController extends GetxController {
  final tab = 0.obs;
  void go(int index) => tab.value = index;
}
