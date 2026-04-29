import 'package:flutter/material.dart';

class OwnerText extends StatelessWidget {
  final String name;
  final Color color;
  final double fontSize;
  final FontWeight fontWeight;

  const OwnerText({
    super.key,
    required this.name,
    this.color = Colors.white,
    this.fontSize = 14,
    this.fontWeight = FontWeight.w600,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      name,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
      ),
    );
  }
}
