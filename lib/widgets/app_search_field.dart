import 'package:flutter/cupertino.dart';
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
    final label = CupertinoColors.label.resolveFrom(context);
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      decoration: null,
      autofocus: autofocus,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: AppFontSize.bodyLarge,
        color: label,
        decoration: TextDecoration.none,
      ),
    );
  }
}
