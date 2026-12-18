import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../storage/session_store.dart';
import '../utils/json.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.status, this.fieldErrors = const {}});
  final String message;
  final int? status;
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

/// Dio wrapper for the Hours Desk API. Adds the access token, renews it with the refresh token before it ends (or after a
/// 401) and turns every failure into an [ApiException] with the server's message.
///
/// Refresh tokens rotate on every use and reusing an old one ends the session, so only one refresh runs at a time.
class ApiClient {
  ApiClient._() {
    final options = BaseOptions(
      baseUrl: AppConfig.apiRoot,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 60),
      headers: {'Accept': 'application/json'},
    );
    _plain = Dio(options);
    _dio = Dio(options);
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (o, handler) async {
        if (!_isAuthPath(o.path) && SessionStore.accessExpired && (SessionStore.refreshToken ?? '').isNotEmpty) {
          await refreshSession();
        }
        final t = SessionStore.accessToken;
        if (t != null && t.isNotEmpty) o.headers['Authorization'] = 'Bearer $t';
        handler.next(o);
      },
      onError: (e, handler) async {
        final o = e.requestOptions;
        if (e.response?.statusCode == 401 && !_isAuthPath(o.path) && o.extra['retried'] != true) {
          if (await refreshSession()) {
            o.extra['retried'] = true;
            o.headers['Authorization'] = 'Bearer ${SessionStore.accessToken}';
            try {
              final res = await _dio.fetch<dynamic>(o);
              handler.resolve(res);
            } on DioException catch (again) {
              handler.next(again);
            }
            return;
          }
          onSessionEnded?.call();
        }
        handler.next(e);
      },
    ));
  }

  static final ApiClient instance = ApiClient._();
  late final Dio _dio;
  late final Dio _plain;
  Future<bool>? _refreshing;

  /// Set by the auth controller: the refresh token was refused, so the person must sign in again.
  void Function()? onSessionEnded;

  static bool _isAuthPath(String path) => path.startsWith('auth/login') || path.startsWith('auth/refresh') || path.startsWith('auth/logout');

  // ---- session ----------------------------------------------------------------------------------------------------------

  Future<Json> login(String email, String password) async {
    final res = await _guard(() => _plain.post('auth/login', data: {'email': email, 'password': password}));
    final data = asJson(res.data);
    await _store(data, res.headers);
    return asJson(data['user']);
  }

  Future<void> logout() async {
    final rt = SessionStore.refreshToken;
    if (rt == null) return;
    try {
      await _plain.post('auth/logout', data: {'refreshToken': rt});
    } catch (_) {
      // Signing out locally is enough; the server session expires by itself.
    }
  }

  /// A fresh access token (renewed when it is about to end). Null when the session is over.
  Future<String?> validAccessToken() async {
    if (SessionStore.accessExpired && !await refreshSession()) return null;
    return SessionStore.accessToken;
  }

  Future<bool> refreshSession() {
    final running = _refreshing;
    if (running != null) return running;
    final next = _doRefresh();
    _refreshing = next;
    next.whenComplete(() => _refreshing = null);
    return next;
  }

  Future<bool> _doRefresh() async {
    final rt = SessionStore.refreshToken;
    if (rt == null || rt.isEmpty) return false;
    try {
      final res = await _plain.post('auth/refresh', data: {'refreshToken': rt});
      final data = asJson(res.data);
      await _store(data, res.headers);
      if (data['user'] is Map) await SessionStore.saveUser(asJson(data['user']));
      return true;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) onSessionEnded?.call();
      return false;
    }
  }

  Future<void> _store(Json data, Headers headers) async {
    await SessionStore.saveTokens(
      access: data['accessToken']?.toString() ?? '',
      expiresIn: asInt(data['expiresIn'], fallback: 900),
      refresh: _refreshCookie(headers),
    );
  }

  /// The refresh token arrives as the `hd_refresh` cookie; a phone keeps it and sends it back in the body.
  static String? _refreshCookie(Headers headers) {
    for (final c in headers.map['set-cookie'] ?? const <String>[]) {
      final part = c.split(';').first.trim();
      if (part.startsWith('hd_refresh=')) return Uri.decodeComponent(part.substring('hd_refresh='.length));
    }
    return null;
  }

  // ---- requests ---------------------------------------------------------------------------------------------------------

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async => (await _guard(() => _dio.get(path, queryParameters: query))).data;
  Future<dynamic> post(String path, {Object? body}) async => (await _guard(() => _dio.post(path, data: body))).data;
  Future<dynamic> patch(String path, {Object? body}) async => (await _guard(() => _dio.patch(path, data: body))).data;
  Future<dynamic> put(String path, {Object? body}) async => (await _guard(() => _dio.put(path, data: body))).data;
  Future<dynamic> delete(String path) async => (await _guard(() => _dio.delete(path))).data;

  Future<dynamic> upload(String path, FormData form, {void Function(int sent, int total)? onProgress}) async =>
      (await _guard(() => _dio.post(path, data: form, onSendProgress: onProgress, options: Options(sendTimeout: const Duration(minutes: 5))))).data;

  Future<List<int>> bytes(String path) async {
    final res = await _guard(() => _dio.get<List<int>>(path, options: Options(responseType: ResponseType.bytes)));
    return (res.data as List<int>?) ?? const [];
  }

  Future<Response> _guard(Future<Response> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw _toException(e);
    }
  }

  ApiException _toException(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    if (data is Map) {
      final raw = data['message'];
      final msg = raw is List ? raw.join('\n') : raw?.toString() ?? 'Something went wrong';
      final fields = <String, String>{};
      final details = data['details'];
      if (details is List) {
        for (final d in details.whereType<Map>()) {
          final errors = d['errors'];
          if (errors is List && errors.isNotEmpty) fields[d['field'].toString()] = errors.first.toString();
        }
      }
      return ApiException(status == 429 ? 'Too many tries. Wait a minute and try again.' : msg, status: status, fieldErrors: fields);
    }
    return switch (e.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.receiveTimeout || DioExceptionType.sendTimeout =>
        ApiException('The server took too long to respond. Please try again.'),
      DioExceptionType.connectionError => ApiException('Cannot reach the server. Check your internet connection.'),
      _ => ApiException('Something went wrong (${status ?? 'network'}).', status: status),
    };
  }
}
