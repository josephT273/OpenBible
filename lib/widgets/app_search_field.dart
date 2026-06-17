import 'package:flutter/cupertino.dart';
import 'package:openbible/theme/app_theme.dart';
import 'package:openbible/theme/tokens.dart';

class AppSearchField extends StatelessWidget {
  final TextEditingController controller;
  final String placeholder;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  const AppSearchField({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.onChanged,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      decoration: null,
      autofocus: autofocus,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: AppFontSize.bodyLarge,
        color: context.appThemeColors.textPrimary,
        decoration: TextDecoration.none,
      ),
    );
  }
}
