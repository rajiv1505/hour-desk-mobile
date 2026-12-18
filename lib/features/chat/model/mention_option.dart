/// One line of the list that opens when typing "@": a person of the group, or "@all".
class MentionOption {
  const MentionOption({required this.id, required this.name, this.avatarKey});

  static const allId = 'all';

  final String id;
  final String name;
  final String? avatarKey;

  bool get isAll => id == allId;
}
