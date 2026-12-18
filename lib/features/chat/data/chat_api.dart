import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/mime.dart';
import '../model/chat_models.dart';

/// A file chosen on the phone, ready to upload.
class UploadFile {
  const UploadFile({required this.path, required this.name, required this.size});
  final String path;
  final String name;
  final int size;
}

/// Every chat call of the Hours Desk API (`/chat/*`).
class ChatApi {
  ChatApi._();
  static final ApiClient _api = ApiClient.instance;

  static Future<ChatMe> me() async => ChatMe.fromJson(asJson(await _api.get('chat/me')));

  static Future<List<ChatConversation>> conversations() async =>
      asJsonList(await _api.get('chat/conversations')).map(ChatConversation.fromJson).toList();

  static Future<ChatConversation> conversation(String id) async => ChatConversation.fromJson(asJson(await _api.get('chat/conversations/$id')));

  static Future<List<ChatPerson>> people() async => asJsonList(await _api.get('chat/people')).map(ChatPerson.fromJson).toList();

  static Future<ChatConversation> startDirect(String userId) async =>
      ChatConversation.fromJson(asJson(await _api.post('chat/conversations', body: {'type': 'DIRECT', 'userId': userId})));

  static Future<ChatConversation> createGroup(String name, List<String> memberIds) async => ChatConversation.fromJson(
      asJson(await _api.post('chat/conversations', body: {'type': 'GROUP', 'name': name, 'memberIds': memberIds})));

  static Future<List<ChatMessage>> messages(String id, {String? before, int limit = 40}) async => asJsonList(
          await _api.get('chat/conversations/$id/messages', query: {'limit': limit, if (before != null) 'before': before}))
      .map(ChatMessage.fromJson)
      .toList();

  static Future<ChatMessage> send(String id, {required String body, String? replyToId, List<String> mentionIds = const [], bool mentionAll = false}) async =>
      ChatMessage.fromJson(asJson(await _api.post('chat/conversations/$id/messages', body: {
        'body': body,
        if (replyToId != null) 'replyToId': replyToId,
        if (mentionIds.isNotEmpty) 'mentionIds': mentionIds,
        if (mentionAll) 'mentionAll': true,
      })));

  static Future<ChatMessage> upload(
    String id,
    List<UploadFile> files, {
    String body = '',
    String? replyToId,
    List<String> mentionIds = const [],
    bool mentionAll = false,
    void Function(int, int)? onProgress,
  }) async {
    final form = FormData();
    if (body.isNotEmpty) form.fields.add(MapEntry('body', body));
    if (replyToId != null) form.fields.add(MapEntry('replyToId', replyToId));
    for (final userId in mentionIds) {
      form.fields.add(MapEntry('mentionIds', userId));
    }
    if (mentionAll) form.fields.add(const MapEntry('mentionAll', 'true'));
    for (final f in files) {
      form.files.add(MapEntry('files', await multipartOf(f.path, f.name)));
    }
    return ChatMessage.fromJson(asJson(await _api.upload('chat/conversations/$id/messages/upload', form, onProgress: onProgress)));
  }

  /// An edit replaces the tags of the message, so the tags that are still in the text are sent again.
  static Future<ChatMessage> edit(String id, String messageId, String body, {List<String> mentionIds = const []}) async =>
      ChatMessage.fromJson(asJson(await _api.patch('chat/conversations/$id/messages/$messageId', body: {'body': body, 'mentionIds': mentionIds})));

  static Future<void> deleteMessage(String id, String messageId) => _api.delete('chat/conversations/$id/messages/$messageId');

  static Future<void> markRead(String id) => _api.post('chat/conversations/$id/read');

  static Future<ChatConversation> addMembers(String id, List<String> userIds) async =>
      ChatConversation.fromJson(asJson(await _api.post('chat/conversations/$id/members', body: {'userIds': userIds})));

  static Future<void> removeMember(String id, String userId) => _api.delete('chat/conversations/$id/members/$userId');

  static Future<ChatConversation> rename(String id, String name) async =>
      ChatConversation.fromJson(asJson(await _api.put('chat/conversations/$id/name', body: {'name': name})));

  static Future<List<int>> fileBytes(ChatAttachment a) => _api.bytes(a.path);
}
