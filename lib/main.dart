import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/component/crash_screen.dart';
import 'core/config/app_config.dart';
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
  runApp(const HoursDeskChatApp());
}

class HoursDeskChatApp extends StatelessWidget {
  const HoursDeskChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppConfig.appName,
      theme: AppTheme.light,
      initialBinding: BindingsBuilder(() => Get.put(AuthController(), permanent: true)),
      initialRoute: SessionStore.isLoggedIn ? Routes.shell : Routes.login,
      getPages: AppPages.pages,
    );
  }
}
