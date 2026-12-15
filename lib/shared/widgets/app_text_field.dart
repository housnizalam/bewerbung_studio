import 'package:flutter/material.dart';

// ==================================================
// SECTION: Shared Application Text Field
// ==================================================

class AppTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hintText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;

  final int maxLines;
  final bool readOnly;
  final bool enabled;

  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.prefixIcon,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.readOnly = false,
    this.enabled = true,
  });

  // ==================================================
  // SECTION: Field Layout
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      readOnly: readOnly,
      enabled: enabled,

      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        alignLabelWithHint: maxLines > 1,

        prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
      ),
    );
  }
}
