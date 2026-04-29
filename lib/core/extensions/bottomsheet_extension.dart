import 'package:flutter/material.dart';

extension BottomSheetExtension on BuildContext {
  Future<void> showAppBottomSheet({
    required Widget child,
    String? title,
    double initialSize = 0.6,
    double minSize = 0.3,
    double maxSize = 0.95,
    double maxWidth = 700,
  }) {
    return showModalBottomSheet(
      context: this,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      useSafeArea: true,
      isDismissible: true,
      enableDrag: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: initialSize,
          minChildSize: minSize,
          maxChildSize: maxSize,
          expand: false,
          builder: (context, scrollController) {
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  child: Column(
                    children: [
                      /// Drag Handle
                      Container(
                        width: 50,
                        height: 6,
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade400,
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),

                      /// Title Section (Stack — Safe Version)
                      if (title != null)
                        SizedBox(
                          height: 48,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              /// Centered Title
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 56),
                                child: Text(
                                  title,
                                  textAlign: TextAlign.center,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),

                              /// Close Button
                              Positioned(
                                right: 0,
                                child: IconButton(
                                  splashRadius: 20,
                                  icon: const Icon(Icons.close),
                                  onPressed: () =>
                                      Navigator.pop(context),
                                ),
                              ),
                            ],
                          ),
                        ),

                      if (title != null)
                        const SizedBox(height: 16),

                      /// Content (Scrollable)
                      Expanded(
                        child: SingleChildScrollView(
                          controller: scrollController,
                          child: child,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}