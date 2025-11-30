import 'package:flutter/material.dart';

class ResultChip extends StatelessWidget {
  final String classification;

  const ResultChip({Key? key, required this.classification}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color chipColor;
    Color textColor = Colors.white;

    switch (classification.toLowerCase()) {
      case 'superior':
        chipColor = Colors.green;
        break;
      case 'regular':
        chipColor = Colors.orange;
        break;
      case 'ruim':
        chipColor = Colors.red;
        break;
      default:
        chipColor = Colors.grey[700]!;
    }

    // 🔹 Limitar o texto para não estourar o card
    final String displayText = classification.length > 30
        ? '${classification.substring(0, 30)}...'
        : classification;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: chipColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        displayText,
        overflow: TextOverflow.ellipsis,
        softWrap: false,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
