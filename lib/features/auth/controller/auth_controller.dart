import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/live/chat_socket.dart';
import '../../../core/network/api_client.dart';
import '../../../core/push/push_service.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/storage/session_store.dart';
import '../../../core/utils/json.dart';

/// Signing in and out with the person's Hours Desk email and password.
class AuthController extends GetxController {
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final busy = false.obs;
  final error = RxnString();
  final hidePassword = true.obs;
  final user = Rx<Json>(SessionStore.user ?? <String, dynamic>{});

  String get userId => user.value['id']?.toString() ?? '';
  String get fullName => user.value['fullName']?.toString() ?? '';
  String get email => user.value['email']?.toString() ?? '';

  @override
  void onInit() {
    super.onInit();
    ApiClient.instance.onSessionEnded = () => logout(expired: true);
  }

  Future<void> login() async {
    final email = emailCtrl.text.trim();
    final password = passwordCtrl.text;
    if (email.isEmpty || password.isEmpty) {
      error.value = 'Enter your email and password.';
      return;
    }
    busy.value = true;
    error.value = null;
    try {
      final me = await ApiClient.instance.login(email, password);
      final permissions = (me['permissions'] as List? ?? const []).map((p) => p.toString());
      if (!permissions.contains('chat:use')) {
        await ApiClient.instance.logout();
        await SessionStore.clear();
        error.value = 'Chat is not switched on for your account. Ask your System Admin.';
        return;
      }
      await SessionStore.saveUser(me);
      user.value = me;
      passwordCtrl.clear();
      PushService.instance.register();
      Get.offAllNamed(Routes.shell);
    } on ApiException catch (e) {
      error.value = e.status == 401 ? 'Wrong email or password.' : e.message;
    } finally {
      busy.value = false;
    }
  }

  bool _leaving = false;

  Future<void> logout({bool expired = false}) async {
    if (_leaving) return;
    _leaving = true;
    try {
      ChatSocket.instance.disconnect();
      if (!expired) await PushService.instance.unregister();
      if (!expired) await ApiClient.instance.logout();
      await SessionStore.clear();
      user.value = <String, dynamic>{};
      Get.offAllNamed(Routes.login);
      if (expired) Get.snackbar('Signed out', 'Your session ended. Please sign in again.');
    } finally {
      _leaving = false;
    }
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    super.onClose();
  }
}
