import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../model/chat_models.dart';
import 'attachment_view.dart';
import 'chat_text.dart';

/// One message: white (theirs) or green (mine), sender name in groups, reply quote, files, time and read ticks.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    required this.mine,
    required this.showSender,
    required this.othersInChat,
    required this.onOpenAttachment,
    required this.onLongPress,
  });

  final ChatMessage message;
  final bool mine;
  final bool showSender;
  final int othersInChat;
  final ValueChanged<ChatAttachment> onOpenAttachment;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final m = message;
    if (m.system) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Text(m.body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted, fontStyle: FontStyle.italic)),
      );
    }
    final maxWidth = MediaQuery.of(context).size.width * 0.78;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: m.deleted ? null : onLongPress,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: EdgeInsets.only(top: showSender ? 8 : 3, bottom: 3),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
          decoration: BoxDecoration(
            color: mine ? AppColors.bubbleOut : AppColors.bubbleIn,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 2, offset: Offset(0, 1))],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showSender)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(m.senderName ?? '', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800, fontSize: 14)),
                ),
              if (m.replyTo != null) _quote(m.replyTo!),
              if (m.deleted)
                const Text('This message was deleted', style: TextStyle(color: AppColors.textMuted, fontStyle: FontStyle.italic))
              else ...[
                for (final a in m.attachments)
                  Padding(padding: const EdgeInsets.only(bottom: 6), child: AttachmentView(attachment: a, onTap: () => onOpenAttachment(a))),
                if (m.body.isNotEmpty) ChatText(text: m.body, names: [for (final t in m.mentions) t.name], mine: mine),
              ],
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (m.editedAt != null && !m.deleted) const Text('edited  ', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  Text(clockTime(m.createdAt), style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                  if (mine && !m.deleted) ...[const SizedBox(width: 4), _ticks(m)],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// One grey tick: sent. Two grey: read by some. Two blue: read by everyone else in the chat.
  Widget _ticks(ChatMessage m) {
    final read = m.readBy.length;
    if (read == 0) return const Icon(Icons.done, size: 16, color: AppColors.textMuted);
    return Icon(Icons.done_all, size: 16, color: read >= othersInChat ? AppColors.readTick : AppColors.textMuted);
  }

  Widget _quote(ChatReply r) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
        border: const Border(left: BorderSide(color: AppColors.primary, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(r.senderName ?? '', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
          Text(r.deleted ? 'Deleted message' : r.snippet, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
