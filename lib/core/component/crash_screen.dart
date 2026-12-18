import 'package:flutter/widgets.dart';

/// What a screen shows when it fails to build. A release build would otherwise draw a blank grey page, which tells nobody
/// what went wrong. This one says so in plain words and prints the error so a screenshot is enough to fix it.
class CrashScreen extends StatelessWidget {
  const CrashScreen({super.key, required this.details});
  final FlutterErrorDetails details;

  @override
  Widget build(BuildContext context) {
    const ink = Color(0xFF14231C);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'This screen could not open',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink, decoration: TextDecoration.none),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Close the app and open it again. If you still see this, send a screenshot of this page to your System Admin.',
                  style: TextStyle(fontSize: 15, color: ink, decoration: TextDecoration.none, fontWeight: FontWeight.w400),
                ),
                const SizedBox(height: 16),
                Text(
                  details.exceptionAsString(),
                  style: const TextStyle(fontSize: 12, color: Color(0xFFB3261E), decoration: TextDecoration.none, fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
