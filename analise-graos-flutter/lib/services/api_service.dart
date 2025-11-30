import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/classification.dart';
import '../models/analysis_result.dart';
import 'auth_service.dart';

class ApiService {
  // Base do backend (sem /api) para conseguir montar a URL da imagem processada
  static const String backendBase = 'http://10.0.2.2:8000';
  static const String baseUrl = '$backendBase/api';

  final AuthService _authService = AuthService();

  Future<AnalysisResult> analyzeImage(
    File imageFile,
    String grainType,
    String grainName,
  ) async {
    final uri = Uri.parse('$baseUrl/analisar-graos/');

    final token = await _authService.getAccessToken();

    final request = http.MultipartRequest('POST', uri)
      ..files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
        ),
      )
      ..fields['grain_type'] = grainType
      ..fields['grain_name'] = grainName;

    if (token != null && token.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer $token';
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;

      final int total = (data['total_estimated'] ?? 0) as int;

      // Montar URL da imagem processada (se vier relativa)
      String? processedImageUrl;
      if (data['processed_image_url'] != null) {
        final p = data['processed_image_url'] as String;
        if (p.startsWith('http')) {
          processedImageUrl = p;
        } else {
          processedImageUrl = '$backendBase$p';
        }
      }

      final areaStats = data['area_stats'] != null
          ? Map<String, dynamic>.from(data['area_stats'])
          : null;

      final countDetails = data['count_details'] != null
          ? Map<String, dynamic>.from(data['count_details'])
          : null;

      final clusters = data['clusters'] != null
          ? Map<String, dynamic>.from(data['clusters'])
          : null;

      final backgroundType = data['background_type'] as String?;

      // Por enquanto, mantemos pureza/impurezas/defeitos fixos
      // pois o backend ainda não separa bons/defeituosos/impurezas.
      // O foco agora é usar os dados reais do JSON no card.
      return AnalysisResult(
        purity: 100.0,
        impurities: 0.0,
        defects: 0.0,
        classification: 'Amostra com $total grãos detectados pelo sistema.',
        totalEstimated: total,
        backgroundType: backgroundType,
        areaStats: areaStats,
        countDetails: countDetails,
        clusters: clusters,
        processedImageUrl: processedImageUrl,
      );
    } else {
      throw Exception(
        'Erro ao chamar API (${response.statusCode}): ${response.body}',
      );
    }
  }

  Future<List<Classification>> getClassifications() async {
    return [];
  }

  Future<void> saveClassification(Classification classification) async {
    return;
  }
}
