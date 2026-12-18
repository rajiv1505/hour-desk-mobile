/// Build-time settings. Override with `--dart-define`, e.g.
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000`
class AppConfig {
  AppConfig._();

  /// The Hours Desk site. The API lives under `/api/v1` on the same host.
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://hours-desk.boxtasks.com');

  /// Trailing slash matters: Dio joins relative paths like `auth/login` straight onto it.
  static const String apiRoot = '$baseUrl/api/v1/';
  static const String socketPath = '/api/v1/chat-socket';

  /// Where the "Get the app" page sends people (the newest APK on GitHub releases by default).
  static const String downloadUrl =
      String.fromEnvironment('APP_DOWNLOAD_URL', defaultValue: 'https://github.com/rajiv1505/hour-desk-mobile/releases/latest');
  static const String iosUrl = String.fromEnvironment('IOS_APP_URL', defaultValue: '');

  static const String appName = 'Hours Desk Chat';
  static const String version = '1.1.0';
}
