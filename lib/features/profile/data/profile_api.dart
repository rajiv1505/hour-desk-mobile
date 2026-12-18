import 'package:dio/dio.dart';
import '../../../core/network/api_client.dart';
import '../../../core/utils/json.dart';
import '../../../core/utils/mime.dart';
import '../../chat/model/presence.dart';
import '../model/chat_profile.dart';

class ProfileApi {
  ProfileApi._();
  static final ApiClient _api = ApiClient.instance;

  static Future<ChatProfile> me() async => ChatProfile.fromJson(asJson(await _api.get('chat/profile')));

  static Future<ChatProfile> update({Presence? status, String? statusText}) async => ChatProfile.fromJson(asJson(await _api.patch(
        'chat/profile',
        body: {if (status != null) 'status': status.code, if (statusText != null) 'statusText': statusText},
      )));

  static Future<ChatProfile> setAvatar(String path, String name) async {
    final form = FormData()..files.add(MapEntry('file', await multipartOf(path, name)));
    return ChatProfile.fromJson(asJson(await _api.upload('chat/profile/avatar', form)));
  }

  static Future<ChatProfile> removeAvatar() async => ChatProfile.fromJson(asJson(await _api.delete('chat/profile/avatar')));
}
