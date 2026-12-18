import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/component/auth_image.dart';
import '../model/chat_models.dart';

/// A photo from a chat, full screen with pinch to zoom.
class ImageViewerScreen extends StatelessWidget {
  const ImageViewerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = Get.arguments as ChatAttachment;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(a.name, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ),
      body: Center(
        child: InteractiveViewer(
          maxScale: 5,
          child: AuthImage(
            path: a.path,
            fit: BoxFit.contain,
            fallback: const CircularProgressIndicator(color: Colors.white),
          ),
        ),
      ),
    );
  }
}
