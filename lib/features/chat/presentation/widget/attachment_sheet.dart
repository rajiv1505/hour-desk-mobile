import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_colors.dart';
import '../../controller/conversation_controller.dart';
import '../../data/chat_api.dart';

/// 04 Attachment picker: Document, Camera, Gallery, Cancel.
class AttachmentSheet extends StatelessWidget {
  const AttachmentSheet({super.key, required this.controller});
  final ConversationController controller;

  static void show(ConversationController c) =>
      Get.bottomSheet(AttachmentSheet(controller: c), backgroundColor: Colors.white, shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))));

  static Future<void> fromCamera(ConversationController c) async {
    final shot = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 85);
    if (shot == null) return;
    await c.sendFiles([await _fromXFile(shot)]);
  }

  static Future<void> _document(ConversationController c) async {
    final res = await FilePicker.pickFiles(allowMultiple: true);
    if (res == null) return;
    final files = res.files.where((f) => f.path != null).map((f) => PickedFile(path: f.path!, name: f.name, size: f.size)).toList();
    await c.sendFiles(files);
  }

  static Future<void> _gallery(ConversationController c) async {
    final shots = await ImagePicker().pickMultiImage(imageQuality: 85, limit: 10);
    if (shots.isEmpty) return;
    await c.sendFiles([for (final s in shots) await _fromXFile(s)]);
  }

  static Future<PickedFile> _fromXFile(XFile x) async => PickedFile(path: x.path, name: x.name, size: await File(x.path).length());

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 16),
            const Text('Share', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _option(Icons.description_outlined, 'Document', const Color(0xFF6D5BD0), _document),
                _option(Icons.photo_camera_outlined, 'Camera', const Color(0xFFD0562C), fromCamera),
                _option(Icons.photo_library_outlined, 'Gallery', AppColors.primary, _gallery),
              ],
            ),
            const SizedBox(height: 20),
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()),
              onPressed: Get.back,
              child: const Text('Cancel'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _option(IconData icon, String label, Color color, Future<void> Function(ConversationController) pick) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        Get.back();
        try {
          await pick(controller);
        } catch (_) {
          Get.snackbar('Could not attach', 'Allow access to files, photos and the camera in the phone settings.');
        }
      },
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
