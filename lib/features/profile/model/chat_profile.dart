import '../../../core/utils/json.dart';
import '../../chat/model/presence.dart';

/// My chat profile (`GET chat/profile`): status, status line, picture and my employee details.
class ChatProfile {
  const ChatProfile({
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
    required this.status,
    this.statusText,
    this.avatarKey,
    this.employee,
  });

  factory ChatProfile.fromJson(Json j) => ChatProfile(
        userId: j['userId']?.toString() ?? '',
        name: j['name']?.toString() ?? '',
        email: j['email']?.toString() ?? '',
        role: j['role']?.toString() ?? '',
        status: Presence.of(j['status']),
        statusText: asStringOrNull(j['statusText']),
        avatarKey: asStringOrNull(j['avatarKey']),
        employee: j['employee'] is Map ? EmployeeInfo.fromJson(asJson(j['employee'])) : null,
      );

  final String userId;
  final String name;
  final String email;
  final String role;
  final Presence status;
  final String? statusText;
  final String? avatarKey;
  final EmployeeInfo? employee;
}

class EmployeeInfo {
  const EmployeeInfo({this.employeeCode, this.jobTitle, this.department, this.joiningDate, this.reportingManager, this.mobileNumber, this.workMode});

  factory EmployeeInfo.fromJson(Json j) => EmployeeInfo(
        employeeCode: asStringOrNull(j['employeeCode']),
        jobTitle: asStringOrNull(j['jobTitle']),
        department: asStringOrNull(j['department']),
        joiningDate: asStringOrNull(j['joiningDate']),
        reportingManager: asStringOrNull(j['reportingManager']),
        mobileNumber: asStringOrNull(j['mobileNumber']),
        workMode: asStringOrNull(j['workMode']),
      );

  final String? employeeCode;
  final String? jobTitle;
  final String? department;
  final String? joiningDate;
  final String? reportingManager;
  final String? mobileNumber;
  final String? workMode;
}
