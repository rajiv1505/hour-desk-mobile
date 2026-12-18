import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../core/live/chat_socket.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/storage/session_store.dart';
import '../../../core/utils/json.dart';
import '../../auth/controller/auth_controller.dart';
import '../data/chat_api.dart';
import '../model/chat_models.dart';

enum ChatFilter { all, unread, groups }

/// The chat list, my chat permissions and the live connection. Lives as long as the person is signed in.
class ChatController extends GetxController with WidgetsBindingObserver {
  static const soundKey = 'pref.sound';
  static const vibrateKey = 'pref.vibrate';

  final me = const ChatMe().obs;
  final conversations = <ChatConversation>[].obs;
  final loading = true.obs;
  final error = RxnString();
  final filter = ChatFilter.all.obs;
  final query = ''.obs;

  /// The chat open on screen, so a new message there does not buzz.
  String? openId;

  StreamSubscription<ChatEvent>? _sub;
  Timer? _debounce;
  Timer? _poll;

  String get meId => Get.find<AuthController>().userId;

  int get unreadChats => conversations.where((c) => c.unread > 0).length;

  List<ChatConversation> get visible {
    final q = query.value.trim().toLowerCase();
    return conversations.where((c) {
      if (filter.value == ChatFilter.unread && c.unread == 0) return false;
      if (filter.value == ChatFilter.groups && !c.isGroup) return false;
      return q.isEmpty || c.name.toLowerCase().contains(q) || (c.lastMessage?.preview.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
    _sub = ChatSocket.instance.events.listen(_onEvent);
    ChatSocket.instance.connect();
    // Without the live connection (blocked network), check for news every 20 seconds.
    _poll = Timer.periodic(const Duration(seconds: 20), (_) {
      if (!ChatSocket.instance.connected.value) refreshList();
    });
    load();
  }

  Future<void> load() async {
    loading.value = conversations.isEmpty;
    error.value = null;
    try {
      final results = await Future.wait([ChatApi.me(), ChatApi.conversations()]);
      me.value = results[0] as ChatMe;
      conversations.assignAll(results[1] as List<ChatConversation>);
    } on ApiException catch (e) {
      error.value = e.message;
    } finally {
      loading.value = false;
    }
  }

  Future<void> refreshList() async {
    try {
      conversations.assignAll(await ChatApi.conversations());
    } catch (_) {
      // Keep what is on screen; the next event or poll tries again.
    }
  }

  void _onEvent(ChatEvent e) {
    if (e.name == 'chat:message') {
      final m = ChatMessage.fromJson(asJson(e.data));
      if (m.senderId != null && m.senderId != meId && m.conversationId != openId) _alert();
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), refreshList);
  }

  void _alert() {
    if (SessionStore.flag(soundKey)) SystemSound.play(SystemSoundType.click);
    if (SessionStore.flag(vibrateKey)) HapticFeedback.mediumImpact();
  }

  void open(ChatConversation c) => Get.toNamed(Routes.conversation, arguments: c);

  /// Opens (or starts) the one-to-one chat with this person.
  Future<void> openDirect(ChatPerson p) async {
    if (!p.canDirect) {
      Get.snackbar('Not available', 'You cannot message ${p.name} one-to-one. Ask your System Admin, or talk in a group.');
      return;
    }
    try {
      final c = await ChatApi.startDirect(p.id);
      refreshList();
      if (Get.isBottomSheetOpen ?? false) Get.back();
      open(c);
    } on ApiException catch (e) {
      Get.snackbar('Could not start the chat', e.message);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ChatSocket.instance.ensureConnected();
      refreshList();
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    _debounce?.cancel();
    _poll?.cancel();
    ChatSocket.instance.disconnect();
    super.onClose();
  }
}
