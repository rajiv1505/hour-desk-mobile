import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/component/person_avatar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../controller/conversation_controller.dart';

/// The people (and @all) that open above the text box while typing "@".
class MentionSuggestions extends StatelessWidget {
  const MentionSuggestions({super.key, required this.controller});
  final ConversationController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final items = controller.suggestions.toList();
      if (items.isEmpty) return const SizedBox.shrink();
      return Container(
        margin: const EdgeInsets.only(bottom: 6),
        constraints: const BoxConstraints(maxHeight: 232),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 10, offset: Offset(0, 2))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 4),
            children: [
              for (final o in items)
                ListTile(
                  dense: true,
                  leading: o.isAll
                      ? const CircleAvatar(radius: 16, backgroundColor: AppColors.mint, child: Icon(Icons.groups_outlined, size: 18, color: AppColors.primary))
                      : PersonAvatar(name: o.name, userId: o.id, avatarKey: o.avatarKey, size: 32),
                  title: Text(o.isAll ? '@all' : o.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: o.isAll ? const Text('Everyone in this group') : null,
                  onTap: () => controller.chooseMention(o),
                ),
            ],
          ),
        ),
      );
    });
  }
}
