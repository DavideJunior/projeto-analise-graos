import 'dart:io';

import 'package:flutter/material.dart';

import '../models/classification.dart';

class ResultsScreen extends StatelessWidget {
  final Classification classification;

  const ResultsScreen({Key? key, required this.classification})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final result = classification.result;

    return Scaffold(
      appBar: AppBar(
        title: Text('Resultados - ${classification.grainName}'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Imagem da amostra
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(classification.imagePath),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 16),

            // Card de resultado
            _buildResultCard(result),

            const SizedBox(height: 16),

            // Card de estatísticas de área (se existir)
            if (result?.areaStats != null)
              _buildAreaStatsCard(result!.areaStats!),

            const SizedBox(height: 16),

            // Informações da análise (data, grão, fazenda, etc.)
            _buildInfoCard(classification),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(result) {
    if (result == null) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Text(
              'Nenhum resultado disponível para esta classificação.',
              style: TextStyle(color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }

    final countDetails = result.countDetails ?? {};
    final total = result.totalEstimated;
    final byClusters = countDetails['by_clusters'];
    final byGlobal = countDetails['by_global_area'];
    final usedFinal = countDetails['used_final'];
    final background = result.backgroundType;

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Resultado da Análise',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 20),

            // Linhas de métricas usando os dados do JSON
            _buildMetricRow(
              'Total estimado de grãos',
              '$total',
              Colors.green,
            ),
            _buildMetricRow(
              'Contagem por clusters',
              byClusters != null ? byClusters.toString() : '-',
              Colors.orange,
            ),
            _buildMetricRow(
              'Contagem por área global',
              byGlobal != null ? byGlobal.toString() : '-',
              Colors.red,
            ),

            const SizedBox(height: 16),

            // Chip de mensagem principal (classification)
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  result.classification,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            const SizedBox(height: 8),

            if (background != null || usedFinal != null)
              Center(
                child: Text(
                  'Fundo: ${background ?? '-'} · Método final: ${usedFinal ?? '-'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[700],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAreaStatsCard(Map<String, dynamic> areaStats) {
    final min = areaStats['min'];
    final median = areaStats['median'];
    final mean = areaStats['mean'];
    final max = areaStats['max'];
    final ref = areaStats['ref'];

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estatísticas de Área (px²)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Mínima', '$min'),
            _buildInfoRow('Mediana', '$median'),
            _buildInfoRow('Média', '$mean'),
            _buildInfoRow('Máxima', '$max'),
            _buildInfoRow('Referência', '$ref'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(Classification classification) {
    final dateString = '${classification.date.day.toString().padLeft(2, '0')}/'
        '${classification.date.month.toString().padLeft(2, '0')}/'
        '${classification.date.year}';

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informações da Análise',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow('Data', dateString),
            _buildInfoRow('Grão', classification.grainName),
            _buildInfoRow('Tipo', classification.grainType),
            _buildInfoRow('Fazenda', classification.farmName),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
