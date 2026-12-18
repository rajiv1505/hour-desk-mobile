import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../controller/conversation_controller.dart';
import '../model/chat_models.dart';
import 'widget/chat_background.dart';
import 'widget/composer.dart';
import 'widget/conversation_app_bar.dart';
import 'widget/day_chip.dart';
import 'widget/message_actions.dart';
import 'widget/message_bubble.dart';

/// 02 / 03 Group conversation and direct message.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  late final ConversationController c;
  late final String _tag;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final chat = Get.arguments as ChatConversation;
    _tag = chat.id;
    c = Get.put(ConversationController(chat), tag: _tag);
    _scroll.addListener(() {
      // The list is reversed: the top (older messages) is the far end.
      if (_scroll.position.pixels > _scroll.position.maxScrollExtent - 300) c.loadMore();
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    Get.delete<ConversationController>(tag: _tag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBackground,
      appBar: ConversationAppBar(controller: c),
      body: ChatBackground(
        child: Column(
          children: [
            Expanded(child: Obx(_messages)),
            Composer(controller: c),
          ],
        ),
      ),
    );
  }

  Widget _messages() {
    if (c.loading.value) return const Center(child: CircularProgressIndicator());
    final items = c.messages.reversed.toList();
    if (items.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text('No messages yet. Say hello!', style: TextStyle(color: AppColors.textMuted)),
        ),
      );
    }
    final chat = c.chat.value;
    final others = (chat.memberCount > 0 ? chat.memberCount : chat.members.length) - 1;
    return ListView.builder(
      controller: _scroll,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      itemCount: items.length + (c.loadingMore.value ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == items.length) return const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator(strokeWidth: 2)));
        final m = items[i];
        final older = i + 1 < items.length ? items[i + 1] : null;
        final mine = m.senderId == c.meId;
        final firstOfRun = older == null || older.senderId != m.senderId || older.system || !sameDay(older.createdAt, m.createdAt);
        return Column(
          children: [
            if (older == null || !sameDay(older.createdAt, m.createdAt)) DayChip(label: dayLabel(m.createdAt)),
            MessageBubble(
              message: m,
              mine: mine,
              showSender: chat.isGroup && !mine && firstOfRun,
              othersInChat: others,
              onOpenAttachment: c.openAttachment,
              onLongPress: () => MessageActions.show(c, m),
            ),
          ],
        );
      },
    );
  }
}
