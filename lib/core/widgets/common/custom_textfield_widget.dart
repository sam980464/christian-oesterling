import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final TextInputType keyboardType;
  final int? minLines;
  final int maxLines;
  final bool isRequired;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    this.keyboardType = TextInputType.text,
    this.minLines,
    this.maxLines = 1,
    this.isRequired = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      minLines: minLines,
      maxLines: maxLines,
      keyboardType: keyboardType,

     
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,

      decoration: InputDecoration(
        labelText: label,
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

      
      validator: validator ??
          (isRequired
              ? (val) =>
                  (val == null || val.trim().isEmpty) ? 'Pflichtfeld' : null
              : null),
    );
  }
}


// class CustomTextField extends StatelessWidget {
//   final TextEditingController controller;
//   final String label;
//   final TextInputType keyboardType;
//   final String? Function(String?)? validator;
//   final bool isRequired;

//   const CustomTextField({
//     super.key,
//     required this.controller,
//     required this.label,
//     this.keyboardType = TextInputType.text,
//     this.validator,
//     this.isRequired = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final vkType = keyboardType == TextInputType.number
//         ? VirtualKeyboardType.Numeric
//         : VirtualKeyboardType.Alphanumeric;

//     return TextFormField(
//       controller: controller,

//       /// Block native keyboard on Android Chrome Web
//       readOnly: PlatformUtils.useVirtualKeyboard,
//       showCursor: true,
//       keyboardType: keyboardType,
//       cursorColor: Colors.white,
//       style: const TextStyle(color: Colors.white),

//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: const TextStyle(color: Colors.white70),
//         floatingLabelStyle: const TextStyle(
//           color: Colors.white,
//           fontWeight: FontWeight.w600,
//         ),
//         filled: true,
//         fillColor: Colors.white.withOpacity(0.1),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.white54),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.white),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.redAccent),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: Colors.red),
//         ),
//       ),

//       onTap: () {
//         if (PlatformUtils.useVirtualKeyboard) {
//           VirtualKeyboardOverlay.open(
//             controller,
//             type: vkType,
//           );
//         }
//       },

//       /// ✅ SINGLE source of truth for validation
//       validator: validator ??
//           (isRequired
//               ? (val) =>
//                   (val == null || val.trim().isEmpty) ? 'Pflichtfeld' : null
//               : null),
//     );
//   }
// }
