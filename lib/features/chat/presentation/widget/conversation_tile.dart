import 'package:flutter/material.dart';
import '../../../../core/component/person_avatar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../model/chat_models.dart';

/// One row of the chat list: avatar, name, "Maya: last message", time and the unread count.
class ConversationTile extends StatelessWidget {
  const ConversationTile({super.key, required this.chat, required this.meId, required this.onTap});
  final ChatConversation chat;
  final String meId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final other = chat.other(meId);
    final last = chat.lastMessage;
    final unread = chat.unread > 0;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            PersonAvatar(name: chat.name, userId: other?.userId ?? chat.id, avatarKey: other?.avatarKey, size: 52),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(chat.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.text)),
                      ),
                      Text(
                        listTime(chat.lastMessageAt),
                        style: TextStyle(fontSize: 13, color: unread ? AppColors.primary : AppColors.textMuted, fontWeight: unread ? FontWeight.w700 : FontWeight.w400),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _preview(last),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: unread ? AppColors.text : AppColors.textMuted, fontSize: 14),
                        ),
                      ),
                      if (chat.mentioned) const Padding(padding: EdgeInsets.only(left: 6), child: Text('@', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800))),
                      if (unread) ...[
                        const SizedBox(width: 6),
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(11)),
                          child: Text('${chat.unread}', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _preview(ChatMessage? m) {
    if (m == null) return chat.isGroup ? 'Group created' : 'Say hello';
    if (m.system) return m.body;
    final who = m.senderId == meId ? 'You' : (m.senderName ?? '').split(' ').first;
    return chat.isGroup || m.senderId == meId ? '$who: ${m.preview}' : m.preview;
  }
}
