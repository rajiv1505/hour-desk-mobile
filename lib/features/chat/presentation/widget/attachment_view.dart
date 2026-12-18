import 'package:flutter/material.dart';
import '../../../../core/component/auth_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../model/chat_models.dart';

/// A photo thumbnail, or the file card ("Mobile chat checklist.pdf · PDF · 240 KB").
class AttachmentView extends StatelessWidget {
  const AttachmentView({super.key, required this.attachment, required this.onTap});
  final ChatAttachment attachment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = attachment;
    if (a.isImage) {
      return GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AuthImage(
            path: a.path,
            width: 240,
            height: 240,
            fallback: Container(width: 240, height: 180, color: AppColors.field, child: const Icon(Icons.image_outlined, color: AppColors.textMuted)),
          ),
        ),
      );
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: AppColors.mint, borderRadius: BorderRadius.circular(10)),
              child: Icon(_icon(a), color: AppColors.primary),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text)),
                  const SizedBox(height: 2),
                  Text('${fileExtension(a.name)} · ${fileSize(a.sizeBytes)}', style: const TextStyle(fontSize: 13, color: AppColors.textMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _icon(ChatAttachment a) => switch (a.kind) {
        'VIDEO' => Icons.movie_outlined,
        'AUDIO' => Icons.audiotrack_outlined,
        _ => Icons.description_outlined,
      };
}
