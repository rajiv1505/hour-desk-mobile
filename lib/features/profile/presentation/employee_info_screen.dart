import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/empty_state.dart';
import '../../../core/component/sub_page_app_bar.dart';
import '../../../core/theme/app_colors.dart';
import '../controller/profile_controller.dart';

/// My own employee details, read only (HR changes them in Hours Desk).
class EmployeeInfoScreen extends GetView<ProfileController> {
  const EmployeeInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Employee information', subtitle: 'Managed by HR'),
      body: Obx(() {
        final p = controller.profile.value;
        if (p == null) return const Center(child: CircularProgressIndicator());
        final e = p.employee;
        final rows = <(String, String?)>[
          ('Name', p.name),
          ('Email', p.email),
          ('Role', p.role.replaceAll('_', ' ')),
          if (e != null) ...[
            ('Employee code', e.employeeCode),
            ('Designation', e.jobTitle),
            ('Department', e.department),
            ('Reporting manager', e.reportingManager),
            ('Joining date', e.joiningDate),
            ('Mobile number', e.mobileNumber),
            ('Work mode', e.workMode?.replaceAll('_', ' ')),
          ],
        ];
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            for (final (label, value) in rows)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.border))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 150, child: Text(label, style: const TextStyle(color: AppColors.textMuted))),
                    Expanded(child: Text((value ?? '').isEmpty ? '—' : value!, style: const TextStyle(fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
            if (e == null)
              const EmptyState(
                icon: Icons.badge_outlined,
                title: 'No employee record',
                message: 'Your account is not linked to an employee record. Ask HR if this looks wrong.',
              ),
          ],
        );
      }),
    );
  }
}
