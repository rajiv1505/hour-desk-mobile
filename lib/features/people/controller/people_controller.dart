import 'dart:async';
import 'package:get/get.dart';
import '../../../core/live/chat_socket.dart';
import '../../../core/network/api_client.dart';
import '../../chat/data/chat_api.dart';
import '../../chat/model/chat_models.dart';

/// Coworkers I can chat with, with their availability.
class PeopleController extends GetxController {
  final people = <ChatPerson>[].obs;
  final loading = false.obs;
  final error = RxnString();
  final query = ''.obs;
  StreamSubscription<ChatEvent>? _sub;

  List<ChatPerson> get visible {
    final q = query.value.trim().toLowerCase();
    if (q.isEmpty) return people;
    return people.where((p) => p.name.toLowerCase().contains(q) || p.role.toLowerCase().contains(q)).toList();
  }

  @override
  void onInit() {
    super.onInit();
    _sub = ChatSocket.instance.events.where((e) => e.name == 'chat:presence').listen((_) => load(quiet: true));
    load();
  }

  Future<void> load({bool quiet = false}) async {
    if (loading.value) return;
    loading.value = !quiet;
    error.value = null;
    try {
      final rows = await ChatApi.people();
      rows.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      people.assignAll(rows);
    } on ApiException catch (e) {
      if (!quiet) error.value = e.message;
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    _sub?.cancel();
    super.onClose();
  }
}
