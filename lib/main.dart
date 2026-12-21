import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/component/crash_screen.dart';
import 'core/config/app_config.dart';
import 'core/push/push_service.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'core/storage/session_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/controller/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (details) => CrashScreen(details: details);
  await GetStorage.init();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark));
  registerAppServices();
  runApp(const HoursDeskChatApp());
  // After the first frame is on its way: never waits for Firebase.
  PushService.instance.init();
}

/// Ready before the first screen is built: the sign-in page and everything after it ask for the auth controller.
/// The type is written out: as `=> Get.put(...)` in a void function Dart would register it as `void`, and nothing finds it.
void registerAppServices() {
  Get.put<AuthController>(AuthController(), permanent: true);
}

class HoursDeskChatApp extends StatelessWidget {
  const HoursDeskChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appName,
      theme: AppTheme.light,
      initialRoute: SessionStore.isLoggedIn ? Routes.shell : Routes.login,
      getPages: AppPages.pages,
    );
  }
}
