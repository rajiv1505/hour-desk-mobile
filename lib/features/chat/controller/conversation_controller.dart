import 'dart:async';
import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../../core/live/chat_socket.dart';
import '../../../core/network/api_client.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/utils/format.dart';
import '../../../core/utils/json.dart';
import '../data/chat_api.dart';
import '../model/chat_models.dart';
import '../model/mention_option.dart';
import 'chat_controller.dart';

/// One open chat: its messages (oldest first), sending, files, replies, edits and read marks.
class ConversationController extends GetxController {
  ConversationController(ChatConversation initial) : chat = initial.obs;

  static const _page = 40;

  final Rx<ChatConversation> chat;
  final messages = <ChatMessage>[].obs;
  final loading = true.obs;
  final loadingMore = false.obs;
  final sending = false.obs;
  final uploadProgress = RxnDouble();
  final replyTo = Rx<ChatMessage?>(null);
  final editing = Rx<ChatMessage?>(null);
  final textCtrl = TextEditingController();

  /// The people (and @all) offered while an "@..." is being typed.
  final suggestions = <MentionOption>[].obs;
  final _tagged = <String, String>{}; // "@name" typed text -> user id
  bool _exhausted = false;

  StreamSubscription<ChatEvent>? _sub;
  Timer? _poll;

  ChatController get list => Get.find<ChatController>();
  String get id => chat.value.id;
  String get meId => list.meId;
  ChatMe get me => list.me.value;

  @override
  void onInit() {
    super.onInit();
    list.openId = id;
    textCtrl.addListener(_updateSuggestions);
    _sub = ChatSocket.instance.events.listen(_onEvent);
    _poll = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!ChatSocket.instance.connected.value) _reloadLatest();
    });
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await ChatApi.messages(id, limit: _page);
      _exhausted = rows.length < _page;
      messages.assignAll(rows);
      _markRead();
    } on ApiException catch (e) {
      Get.snackbar('Could not open the chat', e.message);
    } finally {
      loading.value = false;
    }
  }

  /// Newest page again (read ticks, edits), keeping earlier pages already loaded.
  Future<void> _reloadLatest() async {
    try {
      final rows = await ChatApi.messages(id, limit: _page);
      final byId = {for (final m in messages) m.id: m};
      for (final m in rows) {
        byId[m.id] = m;
      }
      messages.assignAll(byId.values.toList()..sort((a, b) => a.createdAt.compareTo(b.createdAt)));
    } catch (_) {}
  }

  Future<void> loadMore() async {
    if (_exhausted || loadingMore.value || messages.isEmpty) return;
    loadingMore.value = true;
    try {
      final rows = await ChatApi.messages(id, before: messages.first.createdAtRaw, limit: _page);
      _exhausted = rows.length < _page;
      final known = messages.map((m) => m.id).toSet();
      messages.insertAll(0, rows.where((m) => !known.contains(m.id)));
    } catch (_) {
    } finally {
      loadingMore.value = false;
    }
  }

  void _onEvent(ChatEvent e) {
    final data = asJson(e.data);
    switch (e.name) {
      case 'chat:message':
        final m = ChatMessage.fromJson(data);
        if (m.conversationId != id) return;
        _upsert(m);
        if (m.senderId != meId) _markRead();
      case 'chat:read':
        if (data['conversationId'] == id && data['userId'] != meId) _reloadLatest();
      case 'chat:conversation':
        if (data['conversationId'] == id) ChatApi.conversation(id).then((c) => chat.value = c).catchError((_) => chat.value);
      case 'chat:removed':
        if (data['conversationId'] == id) {
          Get.until((route) => route.settings.name == Routes.shell);
          Get.snackbar('Left the chat', 'You are no longer in "${chat.value.name}".');
        }
    }
  }

  void _upsert(ChatMessage m) {
    final i = messages.indexWhere((x) => x.id == m.id);
    if (i >= 0) {
      messages[i] = m;
    } else {
      messages.add(m);
    }
  }

  void _markRead() => ChatApi.markRead(id).then((_) => list.refreshList()).catchError((_) {});

  // ---- writing ----------------------------------------------------------------------------------------------------------

  void startReply(ChatMessage m) {
    editing.value = null;
    replyTo.value = m;
  }

  void startEdit(ChatMessage m) {
    replyTo.value = null;
    editing.value = m;
    _tagged
      ..clear()
      ..addEntries(m.mentions.map((t) => MapEntry(t.name, t.userId)));
    textCtrl.text = m.body;
  }

  void cancelCompose() {
    if (editing.value != null) {
      textCtrl.clear();
      _tagged.clear();
    }
    replyTo.value = null;
    editing.value = null;
  }

  // ---- tagging (@name, @all) --------------------------------------------------------------------------------------------

  static final _openMention = RegExp(r'(^|\s)@([^\s@]*)$');

  /// Where the text box is typing an @name: the text after the last "@" up to the cursor.
  ({String query, int start, int caret})? _mentionAtCaret() {
    final text = textCtrl.text;
    var caret = textCtrl.selection.baseOffset;
    if (caret < 0 || caret > text.length) caret = text.length;
    final m = _openMention.firstMatch(text.substring(0, caret));
    if (m == null) return null;
    final query = m.group(2) ?? '';
    return (query: query, start: caret - query.length - 1, caret: caret);
  }

  void _updateSuggestions() {
    final open = chat.value.isGroup ? _mentionAtCaret() : null;
    if (open == null) {
      if (suggestions.isNotEmpty) suggestions.clear();
      return;
    }
    final q = open.query.toLowerCase();
    final people = chat.value.members
        .where((p) => p.userId != meId && p.name.toLowerCase().contains(q))
        .map((p) => MentionOption(id: p.userId, name: p.name, avatarKey: p.avatarKey));
    final all = me.canMentionAll && 'all'.startsWith(q) ? [const MentionOption(id: MentionOption.allId, name: 'all')] : <MentionOption>[];
    suggestions.assignAll([...all, ...people].take(8));
  }

  /// Puts the chosen name into the text ("Hello @Maya ") and remembers who it is.
  void chooseMention(MentionOption o) {
    final open = _mentionAtCaret();
    if (open == null) return;
    final text = textCtrl.text;
    final before = text.substring(0, open.start);
    final inserted = '@${o.name} ';
    if (!o.isAll) _tagged[o.name] = o.id;
    textCtrl.value = TextEditingValue(
      text: '$before$inserted${text.substring(open.caret)}',
      selection: TextSelection.collapsed(offset: before.length + inserted.length),
    );
  }

  /// Only the people whose @name is still in the text are tagged.
  List<String> _mentionIds(String body) => [
        for (final e in _tagged.entries)
          if (RegExp('@${RegExp.escape(e.key)}(\\s|\$)').hasMatch(body)) e.value,
      ];

  bool _mentionsAll(String body) => RegExp(r'(^|\s)@all\b', caseSensitive: false).hasMatch(body);

  bool canEdit(ChatMessage m) => !m.system && !m.deleted && (m.senderId == meId || me.canEditAny);

  Future<void> send() async {
    final text = textCtrl.text.trim();
    if (text.isEmpty || sending.value) return;
    sending.value = true;
    try {
      final edit = editing.value;
      final ids = _mentionIds(text);
      final saved = edit != null
          ? await ChatApi.edit(id, edit.id, text, mentionIds: ids)
          : await ChatApi.send(id, body: text, replyToId: replyTo.value?.id, mentionIds: ids, mentionAll: _mentionsAll(text));
      _upsert(saved);
      textCtrl.clear();
      _tagged.clear();
      replyTo.value = null;
      editing.value = null;
      list.refreshList();
    } on ApiException catch (e) {
      Get.snackbar('Not sent', e.message);
    } finally {
      sending.value = false;
    }
  }

  Future<void> sendFiles(List<UploadFile> files) async {
    if (files.isEmpty) return;
    final tooBig = files.where((f) => f.size > me.maxFileBytes).toList();
    if (tooBig.isNotEmpty) {
      Get.snackbar('File too large', '${tooBig.first.name} is over ${fileSize(me.maxFileBytes)}. Share a Google Drive link instead.');
      return;
    }
    uploadProgress.value = 0;
    try {
      final caption = textCtrl.text.trim();
      final saved = await ChatApi.upload(id, files.take(10).toList(),
          body: caption,
          replyToId: replyTo.value?.id,
          mentionIds: _mentionIds(caption),
          mentionAll: _mentionsAll(caption),
          onProgress: (s, t) => uploadProgress.value = t > 0 ? s / t : null);
      _upsert(saved);
      textCtrl.clear();
      _tagged.clear();
      replyTo.value = null;
      list.refreshList();
    } on ApiException catch (e) {
      Get.snackbar('Upload failed', e.message);
    } finally {
      uploadProgress.value = null;
    }
  }

  Future<void> deleteMessage(ChatMessage m) async {
    try {
      await ChatApi.deleteMessage(id, m.id);
      await _reloadLatest();
      list.refreshList();
    } on ApiException catch (e) {
      Get.snackbar('Not deleted', e.message);
    }
  }

  /// Photos open in the viewer; other files are saved to the phone and opened with an app that can show them.
  Future<void> openAttachment(ChatAttachment a) async {
    if (a.isImage) {
      Get.toNamed(Routes.imageViewer, arguments: a);
      return;
    }
    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${a.id}_${a.name}');
      if (!await file.exists()) await file.writeAsBytes(await ChatApi.fileBytes(a));
      final result = await OpenFilex.open(file.path);
      if (result.type != ResultType.done) Get.snackbar('Cannot open', 'No app on this phone can open ${a.name}.');
    } on ApiException catch (e) {
      Get.snackbar('Download failed', e.message);
    }
  }

  @override
  void onClose() {
    if (list.openId == id) list.openId = null;
    _sub?.cancel();
    _poll?.cancel();
    textCtrl.removeListener(_updateSuggestions);
    textCtrl.dispose();
    super.onClose();
  }
}
