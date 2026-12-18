import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../chat/model/presence.dart';

/// The mint "Available · Ready to chat  >" card on the Profile page.
class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.status, this.statusText, required this.onTap});
  final Presence status;
  final String? statusText;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.mint,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(width: 14, height: 14, decoration: BoxDecoration(color: status.color, shape: BoxShape.circle)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(status.label, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text)),
                    const SizedBox(height: 2),
                    Text((statusText ?? '').isEmpty ? status.hint : statusText!, style: const TextStyle(color: AppColors.textMuted)),
                  ],
                ),
              ),
              const Text('Change', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
              const Icon(Icons.chevron_right, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
