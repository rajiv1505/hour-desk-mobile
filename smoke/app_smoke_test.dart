import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hours_desk_chat/features/auth/controller/auth_controller.dart';
import 'package:hours_desk_chat/main.dart';

class _Ctl extends GetxController {
  final label = 'probe ok'.obs;
}

class _Probe extends GetView<_Ctl> {
  const _Probe();

  @override
  Widget build(BuildContext context) => Text(controller.label.value, textDirection: TextDirection.ltr);
}

/// Everything the Flutter framework reports while [body] runs, with the widget chain and stack of each error.
Future<String> _errorsDuring(Future<void> Function() body) async {
  final seen = <String>[];
  final previous = FlutterError.onError;
  FlutterError.onError = (d) {
    final where = d.informationCollector?.call().map((n) => n.toString()).join('\n') ?? '';
    seen.add('${d.exceptionAsString()}\n$where\n${d.stack}');
  };
  try {
    await body();
  } finally {
    FlutterError.onError = previous;
  }
  return seen.join('\n-----\n');
}

/// Opens the real app the way a first launch does and checks the sign-in page builds.
/// Run with: flutter test smoke/app_smoke_test.dart
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    final dir = Directory.systemTemp.createTempSync('hd_smoke').path;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('plugins.flutter.io/path_provider'), (call) async => dir);
    await GetStorage.init();
  });

  tearDown(() async {
    await Get.deleteAll(force: true);
    Get.reset();
  });

  testWidgets('control: Get.put then GetView inside GetMaterialApp', (tester) async {
    Get.put(_Ctl(), permanent: true);
    final errors = await _errorsDuring(() async {
      await tester.pumpWidget(const GetMaterialApp(home: _Probe()));
      await tester.pumpAndSettle();
    });
    expect(errors, isEmpty, reason: 'registered after pump: ${Get.isRegistered<_Ctl>()}');
    expect(find.text('probe ok'), findsOneWidget);
  });

  testWidgets('a first launch shows the sign-in page', (tester) async {
    registerAppServices();
    final before = Get.isRegistered<AuthController>();
    final errors = await _errorsDuring(() async {
      await tester.pumpWidget(const HoursDeskChatApp());
      await tester.pumpAndSettle();
    });
    final after = Get.isRegistered<AuthController>();
    expect(errors, isEmpty, reason: 'AuthController registered before pump: $before, after: $after');
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Hours Desk Chat'), findsOneWidget);
  });
}
