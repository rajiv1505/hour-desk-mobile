import '../../../core/utils/json.dart';
import 'presence.dart';

/// What I may do in chat (from the server, after the System Admin's choices).
class ChatMe {
  const ChatMe({
    this.canDirect = false,
    this.canCreateGroup = false,
    this.canManageMembers = false,
    this.canMentionAll = false,
    this.canEditAny = false,
    this.maxFileBytes = 25 * 1024 * 1024,
  });

  factory ChatMe.fromJson(Json j) => ChatMe(
        canDirect: j['canDirect'] == true,
        canCreateGroup: j['canCreateGroup'] == true,
        canManageMembers: j['canManageMembers'] == true,
        canMentionAll: j['canMentionAll'] == true,
        canEditAny: j['canEditAny'] == true,
        maxFileBytes: asInt(j['maxFileBytes'], fallback: 25 * 1024 * 1024),
      );

  final bool canDirect;
  final bool canCreateGroup;
  final bool canManageMembers;
  final bool canMentionAll;
  final bool canEditAny;
  final int maxFileBytes;
}

/// Someone I can chat with or add to a group.
class ChatPerson {
  const ChatPerson({required this.id, required this.name, required this.role, required this.canDirect, required this.status, this.statusText, this.avatarKey});

  factory ChatPerson.fromJson(Json j) => ChatPerson(
        id: j['id'].toString(),
        name: j['name']?.toString() ?? '',
        role: j['role']?.toString() ?? '',
        canDirect: j['canDirect'] == true,
        status: Presence.of(j['status']),
        statusText: asStringOrNull(j['statusText']),
        avatarKey: asStringOrNull(j['avatarKey']),
      );

  final String id;
  final String name;
  final String role;
  final bool canDirect;
  final Presence status;
  final String? statusText;
  final String? avatarKey;
}

class ChatMember {
  const ChatMember({required this.userId, required this.name, required this.isAdmin, required this.status, this.statusText, this.avatarKey});

  factory ChatMember.fromJson(Json j) => ChatMember(
        userId: j['userId'].toString(),
        name: j['name']?.toString() ?? '',
        isAdmin: j['role'] == 'ADMIN',
        status: Presence.of(j['status']),
        statusText: asStringOrNull(j['statusText']),
        avatarKey: asStringOrNull(j['avatarKey']),
      );

  final String userId;
  final String name;
  final bool isAdmin;
  final Presence status;
  final String? statusText;
  final String? avatarKey;
}

class ChatAttachment {
  const ChatAttachment({required this.id, required this.kind, required this.name, required this.mimeType, required this.sizeBytes});

  factory ChatAttachment.fromJson(Json j) => ChatAttachment(
        id: j['id'].toString(),
        kind: j['kind']?.toString() ?? 'FILE',
        name: j['name']?.toString() ?? 'file',
        mimeType: j['mimeType']?.toString() ?? '',
        sizeBytes: asInt(j['sizeBytes']),
      );

  final String id;
  final String kind;
  final String name;
  final String mimeType;
  final int sizeBytes;

  bool get isImage => kind == 'IMAGE';
  String get path => 'chat/attachments/$id/file';
}

class ChatReply {
  const ChatReply({required this.id, this.senderName, required this.snippet, required this.deleted});

  factory ChatReply.fromJson(Json j) =>
      ChatReply(id: j['id'].toString(), senderName: asStringOrNull(j['senderName']), snippet: j['snippet']?.toString() ?? '', deleted: j['deleted'] == true);

  final String id;
  final String? senderName;
  final String snippet;
  final bool deleted;
}

/// Someone tagged in a message with @name.
class ChatMention {
  const ChatMention({required this.userId, required this.name});
  final String userId;
  final String name;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    this.senderId,
    this.senderName,
    required this.system,
    required this.body,
    this.replyTo,
    required this.mentionAll,
    required this.mentions,
    required this.attachments,
    required this.deleted,
    required this.readBy,
    this.editedAt,
    this.editedByName,
    required this.createdAt,
    required this.createdAtRaw,
  });

  factory ChatMessage.fromJson(Json j) => ChatMessage(
        id: j['id'].toString(),
        conversationId: j['conversationId'].toString(),
        senderId: asStringOrNull(j['senderId']),
        senderName: asStringOrNull(j['senderName']),
        system: j['system'] == true,
        body: j['body']?.toString() ?? '',
        replyTo: j['replyTo'] is Map ? ChatReply.fromJson(asJson(j['replyTo'])) : null,
        mentionAll: j['mentionAll'] == true,
        mentions: asJsonList(j['mentions']).map((m) => ChatMention(userId: m['userId'].toString(), name: m['name']?.toString() ?? '')).toList(),
        attachments: asJsonList(j['attachments']).map(ChatAttachment.fromJson).toList(),
        deleted: j['deleted'] == true,
        readBy: asJsonList(j['readBy']).map((r) => r['userId'].toString()).toList(),
        editedAt: j['editedAt'] == null ? null : asDate(j['editedAt']),
        editedByName: asStringOrNull(j['editedByName']),
        createdAt: asDate(j['createdAt']),
        createdAtRaw: j['createdAt']?.toString() ?? '',
      );

  final String id;
  final String conversationId;
  final String? senderId;
  final String? senderName;
  final bool system;
  final String body;
  final ChatReply? replyTo;
  final bool mentionAll;
  final List<ChatMention> mentions;
  final List<ChatAttachment> attachments;
  final bool deleted;
  final List<String> readBy;
  final DateTime? editedAt;
  final String? editedByName;
  final DateTime createdAt;

  /// The server's own timestamp, used as the "load earlier messages" cursor.
  final String createdAtRaw;

  /// One line for the chat list: the text, or what was attached.
  String get preview {
    if (deleted) return 'Message deleted';
    if (body.trim().isNotEmpty) return body.trim().replaceAll('\n', ' ');
    if (attachments.isEmpty) return '';
    if (attachments.length > 1) return '${attachments.length} files';
    return attachments.first.isImage ? 'Photo' : 'Document attached';
  }
}

class ChatConversation {
  const ChatConversation({
    required this.id,
    required this.isGroup,
    required this.name,
    required this.memberCount,
    required this.members,
    required this.isGroupAdmin,
    this.lastMessage,
    required this.unread,
    required this.mentioned,
    required this.lastMessageAt,
  });

  factory ChatConversation.fromJson(Json j) => ChatConversation(
        id: j['id'].toString(),
        isGroup: j['type'] == 'GROUP',
        name: j['name']?.toString() ?? 'Chat',
        memberCount: asInt(j['memberCount']),
        members: asJsonList(j['members']).map(ChatMember.fromJson).toList(),
        isGroupAdmin: j['isGroupAdmin'] == true,
        lastMessage: j['lastMessage'] is Map ? ChatMessage.fromJson(asJson(j['lastMessage'])) : null,
        unread: asInt(j['unread']),
        mentioned: j['mentioned'] == true,
        lastMessageAt: asDate(j['lastMessageAt']),
      );

  final String id;
  final bool isGroup;
  final String name;
  final int memberCount;
  final List<ChatMember> members;
  final bool isGroupAdmin;
  final ChatMessage? lastMessage;
  final int unread;
  final bool mentioned;
  final DateTime lastMessageAt;

  /// The other person of a one-to-one chat.
  ChatMember? other(String meId) => isGroup ? null : members.where((m) => m.userId != meId).firstOrNull;

  /// "Maya, Arjun, Priya + 5" (me left out).
  String memberLine(String meId) {
    final names = members.where((m) => m.userId != meId).map((m) => m.name.split(' ').first).toList();
    if (names.length <= 3) return names.isEmpty ? 'Only you' : names.join(', ');
    return '${names.take(3).join(', ')} + ${names.length - 3}';
  }
}
