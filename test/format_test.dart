import 'package:flutter_test/flutter_test.dart';
import 'package:hours_desk_chat/core/utils/format.dart';
import 'package:hours_desk_chat/core/utils/mime.dart';
import 'package:hours_desk_chat/features/chat/model/chat_models.dart';
import 'package:hours_desk_chat/features/chat/model/presence.dart';

void main() {
  test('initials', () {
    expect(initialsOf('Alex Morgan'), 'AM');
    expect(initialsOf('maya'), 'M');
    expect(initialsOf('  '), '?');
  });

  test('chat list time', () {
    final now = DateTime(2026, 12, 18, 15);
    expect(listTime(DateTime(2026, 12, 18, 9, 5), now: now), '09:05');
    expect(listTime(DateTime(2026, 12, 17, 9), now: now), 'Yesterday');
    expect(listTime(DateTime(2026, 11, 1), now: now), '01/11/26');
    expect(dayLabel(DateTime(2026, 12, 18, 1), now: now), 'Today');
  });

  test('file size and type', () {
    expect(fileSize(500), '500 B');
    expect(fileSize(240 * 1024), '240 KB');
    expect(fileExtension('plan.pdf'), 'PDF');
    expect(fileExtension('README'), 'FILE');
    expect(mimeFor('IMG_01.JPG'), 'image/jpeg');
    expect(mimeFor('notes'), 'application/octet-stream');
  });

  test('presence', () {
    expect(Presence.of('DND'), Presence.dnd);
    expect(Presence.of(null), Presence.online);
    expect(Presence.busy.line('In a meeting'), 'Busy · In a meeting');
  });

  test('message keeps who was tagged', () {
    final m = ChatMessage.fromJson({
      'id': 'm1',
      'conversationId': 'c1',
      'body': 'Hello @all and @Maya R',
      'mentionAll': true,
      'mentions': [
        {'userId': 'u2', 'name': 'Maya R'},
      ],
      'createdAt': '2026-12-18T10:00:00.000Z',
    });
    expect(m.mentionAll, true);
    expect(m.mentions.single.userId, 'u2');
    expect(m.mentions.single.name, 'Maya R');
    expect(ChatMessage.fromJson({'id': 'm2', 'conversationId': 'c1', 'createdAt': '2026-12-18T10:00:00.000Z'}).mentions, isEmpty);
  });

  test('conversation member line leaves me out', () {
    final c = ChatConversation.fromJson({
      'id': 'c1',
      'type': 'GROUP',
      'name': 'Design',
      'memberCount': 6,
      'lastMessageAt': '2026-12-18T10:00:00.000Z',
      'members': [
        for (final n in ['Me Self', 'Maya R', 'Arjun K', 'Priya S', 'Ravi T', 'Neha P']) {'userId': n, 'name': n},
      ],
    });
    expect(c.memberLine('Me Self'), 'Maya, Arjun, Priya + 2');
  });
}
