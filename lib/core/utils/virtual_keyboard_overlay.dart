// import 'package:flutter/material.dart';
// import 'package:virtual_keyboard_multi_language/virtual_keyboard_multi_language.dart';
// import 'platform_utils.dart';

// /// Floating Virtual Keyboard Overlay
// /// Android Chrome Web ONLY
// class VirtualKeyboardOverlay extends StatelessWidget {
//   const VirtualKeyboardOverlay({super.key});

//   static final ValueNotifier<_VKState> _state =
//       ValueNotifier<_VKState>(_VKState.hidden());

//   /// Open virtual keyboard
//   static void open(
//     TextEditingController controller, {
//     VirtualKeyboardType type = VirtualKeyboardType.Alphanumeric,
//   }) {
//     if (!PlatformUtils.useVirtualKeyboard) return;

//     _state.value = _VKState.visible(
//       controller: controller,
//       type: type,
//     );
//   }

//   /// Close virtual keyboard
//   static void close() {
//     if (!PlatformUtils.useVirtualKeyboard) return;
//     _state.value = _VKState.hidden();
//   }

//   @override
//   Widget build(BuildContext context) {
//     if (!PlatformUtils.useVirtualKeyboard) {
//       return const SizedBox.shrink();
//     }

//     return ValueListenableBuilder<_VKState>(
//       valueListenable: _state,
//       builder: (_, state, __) {
//         if (!state.visible || state.controller == null) {
//           return const SizedBox.shrink();
//         }

//         return Positioned(
//           left: 0,
//           right: 0,
//           bottom: 0,
//           child: Material(
//             elevation: 12,
//             color: Colors.black,
//             child: VirtualKeyboard(
//               type: state.type,
//               textColor: Colors.white,
//               defaultLayouts: [
//                 VirtualKeyboardDefaultLayouts.English,
                
//               ],
              

//               preKeyPress: (VirtualKeyboardKey key) {
//                 final controller = state.controller!;
//                 final text = controller.text;


//                 if (key.keyType == VirtualKeyboardKeyType.String) {
//                   controller.text = text + (key.text ?? '');
//                 }

//                 // Action keys (Backspace / Return)
//                 else if (key.keyType == VirtualKeyboardKeyType.Action) {
//                   if (key.action ==
//                       VirtualKeyboardKeyAction.Backspace) {
//                     if (text.isNotEmpty) {
//                       controller.text =
//                           text.substring(0, text.length - 1);
//                     }
//                   } else if (key.action ==
//                       VirtualKeyboardKeyAction.Return) {
//                     VirtualKeyboardOverlay.close();
//                     return;
//                   }
//                 }

//                 // Keep cursor at end
//                 controller.selection = TextSelection.fromPosition(
//                   TextPosition(offset: controller.text.length),
//                 );
//               },
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

// class _VKState {
//   final bool visible;
//   final TextEditingController? controller;
//   final VirtualKeyboardType type;

//   const _VKState._({
//     required this.visible,
//     this.controller,
//     required this.type,
//   });

//   factory _VKState.visible({
//     required TextEditingController controller,
//     required VirtualKeyboardType type,
//   }) {
//     return _VKState._(
//       visible: true,
//       controller: controller,
//       type: type,
//     );
//   }

//   factory _VKState.hidden() {
//     return const _VKState._(
//       visible: false,
//       controller: null,
//       type: VirtualKeyboardType.Alphanumeric,
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:virtual_keyboard_multi_language/virtual_keyboard_multi_language.dart';
import 'platform_utils.dart';

/// Floating Virtual Keyboard Overlay
/// Used ONLY for Android Chrome Web
class VirtualKeyboardOverlay extends StatelessWidget {
  const VirtualKeyboardOverlay({super.key});

  static final ValueNotifier<_VKState> _state =
      ValueNotifier<_VKState>(_VKState.hidden());

  /// Open virtual keyboard
  static void open(
    TextEditingController controller, {
    VirtualKeyboardType type = VirtualKeyboardType.Alphanumeric,
  }) {
    if (!PlatformUtils.useVirtualKeyboard) return;

    _state.value = _VKState.visible(
      controller: controller,
      type: type,
    );
  }

  /// Close virtual keyboard
  static void close() {
    if (!PlatformUtils.useVirtualKeyboard) return;
    _state.value = _VKState.hidden();
  }

  @override
  Widget build(BuildContext context) {
    if (!PlatformUtils.useVirtualKeyboard) {
      return const SizedBox.shrink();
    }

    return ValueListenableBuilder<_VKState>(
      valueListenable: _state,
      builder: (_, state, __) {
        if (!state.visible || state.controller == null) {
          return const SizedBox.shrink();
        }

        return Stack(
          children: [
            /// 🔹 Tap anywhere outside → close keyboard
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  VirtualKeyboardOverlay.close();
                },
              ),
            ),

            /// 🔹 Keyboard at bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Material(
                elevation: 12,
                color: Colors.black,
                child: VirtualKeyboard(
                  type: state.type,
                  textColor: Colors.white,
                  defaultLayouts: const [
                    VirtualKeyboardDefaultLayouts.English,
                  ],
                  preKeyPress: (VirtualKeyboardKey key) {
                    final controller = state.controller!;
                    final text = controller.text;

                    // Character input
                    if (key.keyType == VirtualKeyboardKeyType.String) {
                      controller.text = text + (key.text ?? '');
                    }

                    // Action keys
                    else if (key.keyType ==
                        VirtualKeyboardKeyType.Action) {
                      if (key.action ==
                          VirtualKeyboardKeyAction.Backspace) {
                        if (text.isNotEmpty) {
                          controller.text =
                              text.substring(0, text.length - 1);
                        }
                      } else if (key.action ==
                          VirtualKeyboardKeyAction.Return) {
                        VirtualKeyboardOverlay.close();
                        return;
                      }
                    }

                    // Keep cursor at end
                    controller.selection = TextSelection.fromPosition(
                      TextPosition(offset: controller.text.length),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VKState {
  final bool visible;
  final TextEditingController? controller;
  final VirtualKeyboardType type;

  const _VKState._({
    required this.visible,
    this.controller,
    required this.type,
  });

  factory _VKState.visible({
    required TextEditingController controller,
    required VirtualKeyboardType type,
  }) {
    return _VKState._(
      visible: true,
      controller: controller,
      type: type,
    );
  }

  factory _VKState.hidden() {
    return const _VKState._(
      visible: false,
      controller: null,
      type: VirtualKeyboardType.Alphanumeric,
    );
  }
}

