/// Build-time settings. Override with `--dart-define`, e.g.
/// `flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000`
class AppConfig {
  AppConfig._();

  /// The Hours Desk site. The API lives under `/api/v1` on the same host.
  static const String baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'https://hours-desk.boxtasks.com');

  /// Trailing slash matters: Dio joins relative paths like `auth/login` straight onto it.
  static const String apiRoot = '$baseUrl/api/v1/';
  static const String socketPath = '/api/v1/chat-socket';

  static const String appName = 'Hours Desk Chat';
  static const String version = '1.1.0';
}
