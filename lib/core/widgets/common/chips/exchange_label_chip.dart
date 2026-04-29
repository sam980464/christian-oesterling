import 'package:flutter/material.dart';

class ExchangeLabel extends StatelessWidget {
  final bool exchange;
  final List<String> genres;

  const ExchangeLabel({
    super.key,
    required this.exchange,
    this.genres = const [],
  });

  @override
  Widget build(BuildContext context) {
    final String label;

    if (!exchange) {
      label = "Kein Tausch";
    } else {
      label = "Tausch Verfügbar";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: exchange ? Colors.green.shade600 : Colors.black87,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        label,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
