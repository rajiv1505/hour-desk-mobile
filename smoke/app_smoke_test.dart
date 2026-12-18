import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hours_desk_chat/main.dart';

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

  testWidgets('a first launch shows the sign-in page', (tester) async {
    registerAppServices();
    await tester.pumpWidget(const HoursDeskChatApp());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Hours Desk Chat'), findsOneWidget);
  });
}
