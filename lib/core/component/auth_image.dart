import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../network/api_client.dart';

/// An image from the API (avatars, photos in chats): loaded with a fresh access token.
class AuthImage extends StatefulWidget {
  const AuthImage({super.key, required this.path, this.fit = BoxFit.cover, this.width, this.height, this.fallback});

  /// API path without the `/api/v1/` prefix, e.g. `chat/attachments/<id>/file`.
  final String path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget? fallback;

  @override
  State<AuthImage> createState() => _AuthImageState();
}

class _AuthImageState extends State<AuthImage> {
  late Future<String?> _token = ApiClient.instance.validAccessToken();

  @override
  void didUpdateWidget(AuthImage old) {
    super.didUpdateWidget(old);
    if (old.path != widget.path) _token = ApiClient.instance.validAccessToken();
  }

  @override
  Widget build(BuildContext context) {
    final placeholder = widget.fallback ?? SizedBox(width: widget.width, height: widget.height);
    return FutureBuilder<String?>(
      future: _token,
      builder: (context, snap) {
        final token = snap.data;
        if (token == null) return placeholder;
        return Image.network(
          '${AppConfig.apiRoot}${widget.path}',
          headers: {'Authorization': 'Bearer $token'},
          fit: widget.fit,
          width: widget.width,
          height: widget.height,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => placeholder,
          loadingBuilder: (_, child, progress) => progress == null ? child : placeholder,
        );
      },
    );
  }
}
