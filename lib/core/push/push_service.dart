import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../features/chat/data/chat_api.dart';
import '../../features/chat/model/chat_models.dart';
import '../network/api_client.dart';
import '../routes/app_routes.dart';
import '../storage/session_store.dart';

/// Chat notifications while the app is closed (Firebase Cloud Messaging).
///
/// Safe without Firebase: a build with no `google-services.json` makes [init] fail quietly and everything here then does nothing.
/// Messages that arrive while the app is open need no notification: the live connection already shows them.
class PushService {
  PushService._();
  static final PushService instance = PushService._();

  bool _ready = false;
  String? _token;

  /// Starts listening. Called once at launch, without waiting for it, so a slow Firebase never delays the first screen.
  Future<void> init() async {
    try {
      await Firebase.initializeApp();
      final messaging = FirebaseMessaging.instance;
      FirebaseMessaging.onMessageOpenedApp.listen((m) => _openChat(m.data));
      messaging.onTokenRefresh.listen((t) {
        _token = t;
        register();
      });
      _ready = true;
      final first = await messaging.getInitialMessage();
      if (first != null) Future.delayed(const Duration(milliseconds: 900), () => _openChat(first.data));
      register();
    } catch (e) {
      debugPrint('Push is off (no google-services.json in this build): $e');
    }
  }

  /// Tells the server about this phone. Called after signing in and at launch while signed in.
  Future<void> register() async {
    if (!_ready || !SessionStore.isLoggedIn) return;
    try {
      final messaging = FirebaseMessaging.instance;
      // Android 13+ shows its "Allow notifications?" question here, the first time only.
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      _token ??= await messaging.getToken();
      if (_token == null) return;
      await ApiClient.instance.post('push/device', body: {'token': _token, 'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android'});
    } catch (e) {
      debugPrint('This phone was not registered for notifications: $e');
    }
  }

  /// Called when signing out, while the session still works: the next person on this phone must not get this person's messages.
  Future<void> unregister() async {
    if (!_ready) return;
    try {
      final token = _token ?? await FirebaseMessaging.instance.getToken();
      if (token != null) await ApiClient.instance.post('push/device/unregister', body: {'token': token});
    } catch (e) {
      debugPrint('Could not remove this phone from notifications: $e');
    }
    try {
      await FirebaseMessaging.instance.deleteToken();
    } catch (_) {}
    _token = null;
  }

  /// A tapped notification: the server sends the chat's id as `tag`.
  Future<void> _openChat(Map<String, dynamic> data) async {
    final id = data['tag']?.toString() ?? '';
    if (id.isEmpty || !SessionStore.isLoggedIn) return;
    try {
      if (Get.currentRoute == Routes.conversation && (Get.arguments is ChatConversation) && (Get.arguments as ChatConversation).id == id) return;
      final chat = await ChatApi.conversation(id);
      if (Get.currentRoute == Routes.conversation) {
        Get.offNamed(Routes.conversation, arguments: chat);
      } else {
        Get.toNamed(Routes.conversation, arguments: chat);
      }
    } catch (e) {
      debugPrint('Could not open the chat from the notification: $e');
    }
  }
}
