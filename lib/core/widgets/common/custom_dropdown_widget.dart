import 'package:flutter/material.dart';
import '../../utils/platform_utils.dart';
import '../../utils/virtual_keyboard_overlay.dart';

class CustomDropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  /// Optional custom validator
  final String? Function(T?)? validator;

  /// Required field flag
  final bool isRequired;

  /// Placeholder text when value == null
  final String? hintText;

  const CustomDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.validator,
    this.isRequired = false,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,

      // Close virtual keyboard if open
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
        if (PlatformUtils.useVirtualKeyboard) {
          VirtualKeyboardOverlay.close();
        }
      },

      child: DropdownButtonFormField<T>(
        value: value,

        /// ✅ Prevents "null" from appearing
        hint: hintText != null
            ? Text(
                hintText!,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              )
            : null,

        items: items,
        onChanged: onChanged,

        /// ✅ SINGLE source of truth for validation
        validator: validator ??
            (isRequired
                ? (val) => val == null ? 'Pflichtfeld' : null
                : null),

        dropdownColor: Colors.black87,

        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),

        iconEnabledColor: Colors.white,

        decoration: InputDecoration(
          labelText: label,

          /// Label styling
          labelStyle: const TextStyle(color: Colors.white70),
          floatingLabelStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),

          filled: true,
          fillColor: Colors.white.withOpacity(0.1),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white54),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.red),
          ),
        ),
      ),
    );
  }
}
