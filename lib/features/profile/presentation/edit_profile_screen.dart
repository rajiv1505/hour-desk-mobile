import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/component/person_avatar.dart';
import '../../../core/component/sub_page_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/profile_controller.dart';

/// Change my picture (camera / gallery / remove) and my status line ("In a client call till 4").
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final c = Get.find<ProfileController>();
  late final TextEditingController line = TextEditingController(text: c.profile.value?.statusText ?? '');

  @override
  void dispose() {
    line.dispose();
    super.dispose();
  }

  Future<void> _saveLine() async {
    FocusScope.of(context).unfocus();
    if (await c.setStatusText(line.text)) Get.snackbar('Saved', 'Your status line is updated.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Edit profile', subtitle: 'Photo and status line'),
      body: Obx(() {
        final p = c.profile.value;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            Center(child: PersonAvatar(name: c.name, userId: p?.userId, avatarKey: p?.avatarKey, size: 112)),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: c.saving.value ? null : () => c.pickAvatar(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Camera'),
                ),
                OutlinedButton.icon(
                  onPressed: c.saving.value ? null : () => c.pickAvatar(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Gallery'),
                ),
                if (p?.avatarKey != null)
                  TextButton.icon(
                    onPressed: c.saving.value ? null : c.removeAvatar,
                    icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                    label: const Text('Remove', style: TextStyle(color: AppColors.danger)),
                  ),
              ],
            ),
            if (c.saving.value) const Padding(padding: EdgeInsets.only(top: 12), child: LinearProgressIndicator()),
            const SizedBox(height: 28),
            const Text('Status line', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 4),
            const Text('A short note coworkers see next to your status.', style: TextStyle(color: AppColors.textMuted)),
            const SizedBox(height: 10),
            TextField(
              controller: line,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(hintText: 'e.g. In a client call till 4 PM'),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: c.saving.value ? null : _saveLine, child: const Text('Save status line')),
          ],
        );
      }),
    );
  }
}
