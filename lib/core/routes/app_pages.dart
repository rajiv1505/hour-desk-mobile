import 'package:get/get.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/chat/controller/chat_controller.dart';
import '../../features/chat/presentation/conversation_screen.dart';
import '../../features/chat/presentation/group_info_screen.dart';
import '../../features/chat/presentation/image_viewer_screen.dart';
import '../../features/chat/presentation/pick_people_screen.dart';
import '../../features/people/controller/people_controller.dart';
import '../../features/profile/controller/profile_controller.dart';
import '../../features/profile/presentation/availability_screen.dart';
import '../../features/profile/presentation/edit_profile_screen.dart';
import '../../features/profile/presentation/employee_info_screen.dart';
import '../../features/profile/presentation/get_app_screen.dart';
import '../../features/profile/presentation/notifications_screen.dart';
import '../../features/shell/controller/shell_controller.dart';
import '../../features/shell/presentation/main_shell.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = <GetPage>[
    GetPage(name: Routes.login, page: () => const LoginScreen()),
    GetPage(
      name: Routes.shell,
      page: () => const MainShell(),
      binding: BindingsBuilder(() {
        Get.put(ShellController());
        Get.put(ChatController());
        Get.put(PeopleController());
        Get.put(ProfileController());
      }),
    ),
    GetPage(name: Routes.conversation, page: () => const ConversationScreen()),
    GetPage(name: Routes.groupInfo, page: () => const GroupInfoScreen()),
    GetPage(name: Routes.newGroup, page: () => const PickPeopleScreen(mode: PickMode.newGroup)),
    GetPage(name: Routes.addMembers, page: () => const PickPeopleScreen(mode: PickMode.addMembers)),
    GetPage(name: Routes.imageViewer, page: () => const ImageViewerScreen()),
    GetPage(name: Routes.availability, page: () => const AvailabilityScreen()),
    GetPage(name: Routes.editProfile, page: () => const EditProfileScreen()),
    GetPage(name: Routes.employeeInfo, page: () => const EmployeeInfoScreen()),
    GetPage(name: Routes.notifications, page: () => const NotificationsScreen()),
    GetPage(name: Routes.getApp, page: () => const GetAppScreen()),
  ];
}
