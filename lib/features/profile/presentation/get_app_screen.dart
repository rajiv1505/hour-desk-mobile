import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/component/app_logo.dart';
import '../../../core/component/menu_tile.dart';
import '../../../core/component/sub_page_app_bar.dart';
import '../../../core/config/app_config.dart';
import '../../../core/theme/app_colors.dart';

/// 08 Get the app: Android, iPhone, copy the download link.
class GetAppScreen extends StatelessWidget {
  const GetAppScreen({super.key});

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) Get.snackbar('Cannot open', url);
  }

  @override
  Widget build(BuildContext context) {
    final hasIos = AppConfig.iosUrl.isNotEmpty;
    return Scaffold(
      appBar: const SubPageAppBar(title: 'Get the app', subtitle: 'Install on your phone'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
        children: [
          const Center(child: AppLogo(size: 88)),
          const SizedBox(height: 16),
          const Text(AppConfig.appName, textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Version ${AppConfig.version}', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 24),
          MenuTile(icon: Icons.android, title: 'Android', subtitle: 'Download the APK', onTap: () => _open(AppConfig.downloadUrl)),
          MenuTile(
            icon: Icons.phone_iphone,
            title: 'iPhone',
            subtitle: hasIos ? 'Open the App Store page' : 'Coming soon',
            onTap: hasIos ? () => _open(AppConfig.iosUrl) : null,
            trailing: hasIos ? null : const SizedBox.shrink(),
          ),
          MenuTile(
            icon: Icons.link,
            title: 'Copy download link',
            subtitle: 'Share it with a coworker',
            trailing: const Icon(Icons.copy, color: AppColors.textMuted, size: 20),
            onTap: () {
              Clipboard.setData(const ClipboardData(text: AppConfig.downloadUrl));
              Get.snackbar('Link copied', AppConfig.downloadUrl);
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: AppColors.mintSoft, borderRadius: BorderRadius.circular(16)),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, color: AppColors.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'On Android, open the downloaded file and allow "Install unknown apps" for your browser when asked. '
                    'Sign in with your Hours Desk email and password.',
                    style: TextStyle(color: AppColors.text, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
