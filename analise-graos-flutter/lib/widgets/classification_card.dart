import 'package:flutter/material.dart';
import 'dart:io';
import '../models/classification.dart';
import 'result_chip.dart';

class ClassificationCard extends StatelessWidget {
  final Classification classification;
  final VoidCallback onTap;

  const ClassificationCard({
    Key? key,
    required this.classification,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              // Imagem do grão
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  image: DecorationImage(
                    image: FileImage(File(classification.imagePath)),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(width: 12),
              
              // Informações
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Classificação ${classification.grainName}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 4),
                    Text(
                      classification.farmName,
                      style: TextStyle(
                        color: Colors.grey[600],
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      '${classification.date.day}/${classification.date.month}/${classification.date.year}',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Chip de resultado (se disponível)
              if (classification.result != null)
                ResultChip(classification: classification.result!.classification),
            ],
          ),
        ),
      ),
    );
  }
}