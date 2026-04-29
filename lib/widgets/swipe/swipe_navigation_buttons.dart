import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SwipeNavigationButtons extends StatelessWidget {
  final int currentIndex;
  final int total;
  final List<QueryDocumentSnapshot> docs;
  final String username;
  final void Function(int newIndex, bool swipeLeft) onIndexChanged;
  final void Function(
    int index,
    String docId,
    List<dynamic>? seenUsers,
    String playlistOwner,
  ) onMarkSeen;

  const SwipeNavigationButtons({
    super.key,
    required this.currentIndex,
    required this.total,
    required this.docs,
    required this.username,
    required this.onIndexChanged,
    required this.onMarkSeen,
  });

  @override
  Widget build(BuildContext context) {
    if (docs.isEmpty) return const SizedBox.shrink();

    final currentDoc = docs[currentIndex];
    final currentData = currentDoc.data() as Map<String, dynamic>;
    final seenUsers = currentData["seenUsers"] as List<dynamic>?;
    final playlistOwner = currentData["createdBy"] ?? "Unbekannt";

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ◀ Previous
              ElevatedButton(
                onPressed: currentIndex > 0
                    ? () {
                        final newIndex = currentIndex - 1;
                        onIndexChanged(newIndex, false);

                        final data =
                            docs[newIndex].data() as Map<String, dynamic>;
                        final owner = data["createdBy"] ?? "Unbekannt";

                        onMarkSeen(
                          newIndex,
                          docs[newIndex].id,
                          data["seenUsers"],
                          owner,
                        );
                      }
                    : null,
                style: _buttonStyle(context),
                child: const _NavButtonContent(
                  icon: Icons.arrow_back,
                  text: "Vorheriges",
                ),
              ),

              const SizedBox(width: 12),

              // ▶ Next
              ElevatedButton(
                onPressed: currentIndex < total - 1
                    ? () {
                        final newIndex = currentIndex + 1;
                        onIndexChanged(newIndex, true);

                        final data =
                            docs[newIndex].data() as Map<String, dynamic>;
                        final owner = data["createdBy"] ?? "Unbekannt";

                        onMarkSeen(
                          newIndex,
                          docs[newIndex].id,
                          data["seenUsers"],
                          owner,
                        );
                      }
                    : null,
                style: _buttonStyle(context),
                child: const _NavButtonContent(
                  icon: Icons.arrow_forward,
                  text: "Nächstes",
                  reverse: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Profil ${currentIndex + 1} von $total",
            style: const TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  ButtonStyle _buttonStyle(BuildContext context) {
    return ElevatedButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: Colors.blue.shade700,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      shape: const StadiumBorder(),
      side: const BorderSide(color: Colors.grey, width: 1),
      elevation: 2,
    );
  }
}

/// 🔹 Internal reusable button UI
class _NavButtonContent extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool reverse;

  const _NavButtonContent({
    required this.icon,
    required this.text,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    final children = [
      Icon(icon, size: 20),
      const SizedBox(width: 6),
      Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ];

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: reverse ? children.reversed.toList() : children,
    );
  }
}
