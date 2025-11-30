import 'analysis_result.dart';

class Classification {
  final String id;
  final String grainName;
  final String grainType;
  final String imagePath;
  final DateTime date;
  final String farmName;
  final AnalysisResult? result;

  Classification({
    required this.id,
    required this.grainName,
    required this.grainType,
    required this.imagePath,
    required this.date,
    required this.farmName, // ✅ Agora é obrigatório
    this.result,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'grainName': grainName,
      'grainType': grainType,
      'imagePath': imagePath,
      'date': date.toIso8601String(),
      'farmName': farmName,
      'result': result?.toJson(),
    };
  }

  static Classification fromJson(Map<String, dynamic> json) {
    return Classification(
      id: json['id'],
      grainName: json['grainName'],
      grainType: json['grainType'],
      imagePath: json['imagePath'],
      date: DateTime.parse(json['date']),
      farmName: json['farmName'], // ✅ Sem valor padrão
      result: json['result'] != null ? AnalysisResult.fromJson(json['result']) : null,
    );
  }
}