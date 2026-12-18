import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';

/// The text of a message: links open (a Google Drive link is how big files are shared), @names and @all are highlighted.
class ChatText extends StatefulWidget {
  const ChatText({super.key, required this.text, required this.names, required this.mine});
  final String text;
  final List<String> names;
  final bool mine;

  @override
  State<ChatText> createState() => _ChatTextState();
}

class _ChatTextState extends State<ChatText> {
  static final _url = RegExp(r'https?://[^\s<]+[^\s<.,;:!?)\]]');
  final _taps = <TapGestureRecognizer>[];

  void _releaseTaps() {
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
  }

  @override
  void dispose() {
    _releaseTaps();
    super.dispose();
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok) Get.snackbar('Cannot open', url);
  }

  RegExp get _mention {
    final names = [...widget.names]..sort((a, b) => b.length.compareTo(a.length));
    final tagged = names.isEmpty ? '' : '|@(?:${names.map(RegExp.escape).join('|')})';
    return RegExp('(@all\\b$tagged)', caseSensitive: false);
  }

  List<InlineSpan> _withMentions(String part) {
    final pattern = _mention;
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in pattern.allMatches(part)) {
      if (m.start > last) spans.add(TextSpan(text: part.substring(last, m.start)));
      spans.add(TextSpan(
        text: m.group(0),
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.primaryDark,
          backgroundColor: widget.mine ? AppColors.primary.withValues(alpha: 0.15) : const Color(0xB3FCE9A8),
        ),
      ));
      last = m.end;
    }
    if (last < part.length) spans.add(TextSpan(text: part.substring(last)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    _releaseTaps();
    final text = widget.text;
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in _url.allMatches(text)) {
      if (m.start > last) spans.addAll(_withMentions(text.substring(last, m.start)));
      final link = m.group(0)!;
      final tap = TapGestureRecognizer()..onTap = () => _open(link);
      _taps.add(tap);
      spans.add(TextSpan(text: link, recognizer: tap, style: const TextStyle(color: Color(0xFF1D5FD1), decoration: TextDecoration.underline)));
      last = m.end;
    }
    if (last < text.length) spans.addAll(_withMentions(text.substring(last)));
    return Text.rich(
      TextSpan(style: const TextStyle(fontSize: 16, color: AppColors.text, height: 1.3), children: spans),
    );
  }
}
