import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/sub_page_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../../chat/model/presence.dart';
import '../controller/profile_controller.dart';

/// 07 Set availability: six statuses and Save status.
class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  final c = Get.find<ProfileController>();
  late Presence chosen = c.status;

  Future<void> _save() async {
    if (await c.setStatus(chosen)) {
      Get.back();
      Get.snackbar('Status saved', 'Coworkers now see you as ${chosen.label}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Set availability', subtitle: 'Visible to coworkers'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          for (final p in Presence.values)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: chosen == p ? AppColors.mint : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: chosen == p ? AppColors.primary : AppColors.border, width: chosen == p ? 1.5 : 1),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => setState(() => chosen = p),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(width: 14, height: 14, decoration: BoxDecoration(color: p.color, shape: BoxShape.circle)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                              Text(p.hint, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                            ],
                          ),
                        ),
                        Icon(chosen == p ? Icons.radio_button_checked : Icons.radio_button_off, color: chosen == p ? AppColors.primary : AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Obx(() => FilledButton(
                onPressed: c.saving.value ? null : _save,
                child: c.saving.value
                    ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Save status'),
              )),
        ),
      ),
    );
  }
}
