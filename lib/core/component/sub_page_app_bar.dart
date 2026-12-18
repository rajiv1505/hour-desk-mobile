import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/app_colors.dart';

/// The back arrow + bold title + grey subtitle header of the profile pages ("Set availability / Visible to coworkers").
class SubPageAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SubPageAppBar({super.key, required this.title, this.subtitle, this.actions});
  final String title;
  final String? subtitle;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      toolbarHeight: 72,
      leading: IconButton(tooltip: 'Back', icon: const Icon(Icons.arrow_back), onPressed: Get.back),
      titleSpacing: 0,
      actions: actions,
      shape: const Border(bottom: BorderSide(color: AppColors.border)),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.text)),
          if (subtitle != null) Text(subtitle!, style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontWeight: FontWeight.w400)),
        ],
      ),
    );
  }
}
