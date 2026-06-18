import 'dart:io' show Platform;
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/widgets/glass_navigation_bar.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  int _rating = 0;
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  String _getPlatform() {
    try {
      if (Platform.isAndroid) return "android";
      if (Platform.isIOS) return "ios";
      if (Platform.isLinux) return "linux";
      if (Platform.isMacOS) return "macos";
      if (Platform.isWindows) return "windows";
    } catch (_) {}
    return "web";
  }

  Future<void> _submit() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) return;

    setState(() => _sending = true);

    try {
      final body = <String, String>{
        "message": message,
        "platform": _getPlatform(),
      };
      if (_rating > 0) body["rating"] = _rating.toString();
      final email = _emailController.text.trim();
      if (email.isNotEmpty) body["email"] = email;

      final response = await http.post(
        Uri.parse("https://open-bible-mu.vercel.app/api/feedback"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );

      if (mounted) {
        setState(() => _sent = response.statusCode == 200);
      }
    } catch (_) {
      if (mounted) setState(() => _sent = true);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = CupertinoTheme.of(context).primaryColor;
    final bg = context.appThemeColors.cardBackground;

    return CupertinoPageScaffold(
      navigationBar: GlassNavigationBar(
        middle: Text("Feedback"),
      ),
      child: SafeArea(
        child: _sent
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(CupertinoIcons.check_mark_circled_solid,
                        size: 64, color: primary),
                    const SizedBox(height: 16),
                    const Text("Thank you!",
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.none)),
                    const SizedBox(height: 8),
                    const Text("Your feedback has been sent.",
                        style: TextStyle(
                            fontSize: 15, decoration: TextDecoration.none)),
                    const SizedBox(height: 24),
                    CupertinoButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Done"),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (i) {
                        final filled = i < _rating;
                        return CupertinoButton(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          onPressed: () =>
                              setState(() => _rating = filled ? i : i + 1),
                          child: Icon(
                            filled
                                ? CupertinoIcons.star_fill
                                : CupertinoIcons.star,
                            size: 36,
                            color: filled
                                ? CupertinoColors.systemYellow
                                : CupertinoColors.systemGrey3,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 16),
                    CupertinoTextField(
                      controller: _emailController,
                      placeholder: "Email (optional)",
                      keyboardType: TextInputType.emailAddress,
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      padding: const EdgeInsets.all(12),
                      style: const TextStyle(
                          fontSize: 16, decoration: TextDecoration.none),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: CupertinoTextField(
                        controller: _messageController,
                        placeholder: "Describe your feedback...",
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.all(12),
                        keyboardType: TextInputType.multiline,
                        maxLines: null,
                        expands: true,
                        textAlignVertical: TextAlignVertical.top,
                        style: const TextStyle(
                            fontSize: 16, decoration: TextDecoration.none),
                      ),
                    ),
                    const SizedBox(height: 16),
                    CupertinoButton.filled(
                      onPressed: _sending ? null : _submit,
                      child: _sending
                          ? const CupertinoActivityIndicator()
                          : const Text("Send Feedback"),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
