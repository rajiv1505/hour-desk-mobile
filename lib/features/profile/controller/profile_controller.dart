import 'dart:io';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/session_store.dart';
import '../../auth/controller/auth_controller.dart';
import '../../chat/controller/chat_controller.dart';
import '../../chat/model/presence.dart';
import '../../people/controller/people_controller.dart';
import '../data/profile_api.dart';
import '../model/chat_profile.dart';

/// My availability, status line, picture and employee details.
class ProfileController extends GetxController {
  final profile = Rxn<ChatProfile>();
  final loading = false.obs;
  final saving = false.obs;
  final sound = SessionStore.flag(ChatController.soundKey).obs;
  final vibrate = SessionStore.flag(ChatController.vibrateKey).obs;

  String get name => profile.value?.name ?? Get.find<AuthController>().fullName;
  Presence get status => profile.value?.status ?? Presence.online;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    loading.value = profile.value == null;
    try {
      profile.value = await ProfileApi.me();
    } on ApiException catch (e) {
      if (profile.value == null) Get.snackbar('Profile', e.message);
    } finally {
      loading.value = false;
    }
  }

  Future<bool> _save(Future<ChatProfile> Function() call, String failTitle) async {
    if (saving.value) return false;
    saving.value = true;
    try {
      profile.value = await call();
      if (Get.isRegistered<PeopleController>()) Get.find<PeopleController>().load(quiet: true);
      return true;
    } on ApiException catch (e) {
      Get.snackbar(failTitle, e.message);
      return false;
    } finally {
      saving.value = false;
    }
  }

  Future<bool> setStatus(Presence p) => _save(() => ProfileApi.update(status: p), 'Status not saved');

  Future<bool> setStatusText(String text) => _save(() => ProfileApi.update(statusText: text.trim()), 'Status line not saved');

  Future<void> pickAvatar(ImageSource source) async {
    final XFile? shot;
    try {
      shot = await ImagePicker().pickImage(source: source, maxWidth: 512, maxHeight: 512, imageQuality: 80);
    } catch (_) {
      Get.snackbar('Photo', 'Allow access to photos and the camera in the phone settings.');
      return;
    }
    if (shot == null) return;
    final String path = shot.path;
    final size = await File(path).length();
    if (size > 2 * 1024 * 1024) {
      Get.snackbar('Picture too large', 'Choose a picture under 2 MB.');
      return;
    }
    final name = shot.name.contains('.') ? shot.name : '${shot.name}.jpg';
    await _save(() => ProfileApi.setAvatar(path, name), 'Picture not saved');
  }

  Future<void> removeAvatar() async {
    await _save(ProfileApi.removeAvatar, 'Picture not removed');
  }

  void setSound(bool on) {
    sound.value = on;
    SessionStore.setFlag(ChatController.soundKey, on);
  }

  void setVibrate(bool on) {
    vibrate.value = on;
    SessionStore.setFlag(ChatController.vibrateKey, on);
  }
}
