import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/person_avatar.dart';
import '../../../core/component/search_field.dart';
import '../../../core/component/sub_page_app_bar.dart';
import '../../../core/network/api_client.dart';
import '../../people/controller/people_controller.dart';
import '../controller/chat_controller.dart';
import '../controller/conversation_controller.dart';
import '../data/chat_api.dart';

enum PickMode { newGroup, addMembers }

/// Choose people: for a new group (with its name) or to add to an open group.
class PickPeopleScreen extends StatefulWidget {
  const PickPeopleScreen({super.key, required this.mode});
  final PickMode mode;

  @override
  State<PickPeopleScreen> createState() => _PickPeopleScreenState();
}

class _PickPeopleScreenState extends State<PickPeopleScreen> {
  final people = Get.find<PeopleController>();
  final nameCtrl = TextEditingController();
  final picked = <String>{};
  ConversationController? convo;
  String q = '';
  bool busy = false;

  bool get isNew => widget.mode == PickMode.newGroup;

  @override
  void initState() {
    super.initState();
    if (!isNew) convo = Get.arguments as ConversationController;
    people.load(quiet: people.people.isNotEmpty);
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (picked.isEmpty) return;
    if (isNew && nameCtrl.text.trim().isEmpty) {
      Get.snackbar('Group name', 'Give the group a name.');
      return;
    }
    setState(() => busy = true);
    try {
      final chats = Get.find<ChatController>();
      if (isNew) {
        final c = await ChatApi.createGroup(nameCtrl.text.trim(), picked.toList());
        chats.refreshList();
        Get.back();
        chats.open(c);
      } else {
        convo!.chat.value = await ChatApi.addMembers(convo!.id, picked.toList());
        chats.refreshList();
        Get.back();
      }
    } on ApiException catch (e) {
      Get.snackbar('Not saved', e.message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final inside = convo?.chat.value.members.map((m) => m.userId).toSet() ?? <String>{};
    return Scaffold(
      appBar: SubPageAppBar(title: isNew ? 'New group' : 'Add members', subtitle: '${picked.length} selected'),
      floatingActionButton: picked.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: busy ? null : _save,
              icon: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.check),
              label: Text(isNew ? 'Create group' : 'Add'),
            ),
      body: Column(
        children: [
          if (isNew)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Group name'), textCapitalization: TextCapitalization.words),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: SearchField(hint: 'Search people', onChanged: (v) => setState(() => q = v.trim().toLowerCase())),
          ),
          Expanded(
            child: Obx(() {
              final rows = people.people.where((p) => !inside.contains(p.id) && (q.isEmpty || p.name.toLowerCase().contains(q))).toList();
              if (people.loading.value && rows.isEmpty) return const Center(child: CircularProgressIndicator());
              return ListView.builder(
                padding: const EdgeInsets.only(bottom: 96),
                itemCount: rows.length,
                itemBuilder: (_, i) {
                  final p = rows[i];
                  return CheckboxListTile(
                    value: picked.contains(p.id),
                    onChanged: (on) => setState(() {
                      if (on == true) {
                        picked.add(p.id);
                      } else {
                        picked.remove(p.id);
                      }
                    }),
                    secondary: PersonAvatar(name: p.name, userId: p.id, avatarKey: p.avatarKey, size: 44),
                    title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(p.role.replaceAll('_', ' ').toLowerCase()),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
