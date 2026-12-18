import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../controller/conversation_controller.dart';
import 'attachment_sheet.dart';
import 'mention_suggestions.dart';

/// The white "Message" pill with attach and camera, and the round green send button.
class Composer extends StatelessWidget {
  const Composer({super.key, required this.controller});
  final ConversationController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MentionSuggestions(controller: c),
            Obx(() {
              final p = c.uploadProgress.value;
              if (c.uploadProgress.value == null && !c.sending.value) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: LinearProgressIndicator(value: p, minHeight: 3, color: AppColors.primary, backgroundColor: AppColors.mint),
              );
            }),
            Obx(() {
              final edit = c.editing.value;
              final reply = c.replyTo.value;
              if (edit == null && reply == null) return const SizedBox.shrink();
              return _ComposeBar(
                title: edit != null ? 'Editing message' : 'Replying to ${reply!.senderName ?? ''}',
                text: (edit ?? reply)!.preview,
                onClose: c.cancelCompose,
              );
            }),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: 'Attach',
                          icon: const Icon(Icons.attach_file, color: AppColors.textMuted),
                          onPressed: () => AttachmentSheet.show(c),
                        ),
                        Expanded(
                          child: TextField(
                            controller: c.textCtrl,
                            minLines: 1,
                            maxLines: 5,
                            maxLength: 4000,
                            buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: InputDecoration(
                              hintText: c.chat.value.isGroup ? 'Message (@ to tag)' : 'Message',
                              filled: false,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Camera',
                          icon: const Icon(Icons.photo_camera_outlined, color: AppColors.textMuted),
                          onPressed: () => AttachmentSheet.fromCamera(c),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Obx(() => SizedBox(
                      width: 52,
                      height: 52,
                      child: FloatingActionButton(
                        heroTag: null,
                        elevation: 0,
                        tooltip: c.editing.value != null ? 'Save' : 'Send',
                        onPressed: c.sending.value ? null : c.send,
                        child: Icon(c.editing.value != null ? Icons.check : Icons.send, size: 22),
                      ),
                    )),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ComposeBar extends StatelessWidget {
  const _ComposeBar({required this.title, required this.text, required this.onClose});
  final String title;
  final String text;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: const Border(left: BorderSide(color: AppColors.primary, width: 3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700, fontSize: 13)),
                Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.textMuted)),
              ],
            ),
          ),
          IconButton(tooltip: 'Cancel', icon: const Icon(Icons.close, size: 20), onPressed: onClose),
        ],
      ),
    );
  }
}
