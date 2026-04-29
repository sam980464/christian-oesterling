import 'package:flutter/material.dart';

class GenresText extends StatelessWidget {
  final List<String> genres;

  const GenresText({super.key, required this.genres});

  @override
  Widget build(BuildContext context) {
    if (genres.isEmpty) return const SizedBox.shrink();

    return Text(
      "Genres: ${genres.join(', ')}",
      style: const TextStyle(
        fontSize: 12,
        color: Colors.black87,
      ),
    );
  }
}
