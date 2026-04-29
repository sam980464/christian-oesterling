import 'package:flutter/material.dart';
import 'package:music_swap/core/extensions/snackbar_extension.dart';

class BiographyButton extends StatelessWidget {
  final String? biography;

  const BiographyButton({super.key, required this.biography});

  void _openBottomSheet(BuildContext context) {
    if (biography == null || biography!.trim().isEmpty) {
      context.showSnackBar(
        "Für diesen Influencer ist keine Biografie verfügbar.",
      );
      return;
    }

showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.transparent,
  useSafeArea: true,
  isDismissible: true,
  enableDrag: true,
  builder: (context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 700),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  /// Drag Handle
                  Container(
                    width: 40,
                    height: 5,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),

                  /// Title + Close
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(width: 24),
                      const Text(
                        "Biografie",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Text(
                        biography!,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = biography == null || biography!.trim().isEmpty;

    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
        onPressed: isDisabled
            ? () {
                context.showSnackBar(
                  "Für diesen Influencer ist keine Biografie verfügbar.",
                );
              }
            : () => _openBottomSheet(context),
        icon: const Icon(Icons.person_outline, size: 16),
        label: const Text("Biografie anzeigen"),
        style: OutlinedButton.styleFrom(
          foregroundColor: isDisabled ? Colors.grey : Colors.black,
        ),
      ),
    );
  }
}
