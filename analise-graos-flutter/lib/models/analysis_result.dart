class AnalysisResult {
  // Ainda deixamos esses campos por compatibilidade,
  // mas agora eles não são mais o foco principal.
  final double purity;
  final double impurities;
  final double defects;
  final String classification;

  // 🌾 Campos vindos do backend
  final int totalEstimated;
  final String? backgroundType;
  final Map<String, dynamic>? areaStats;
  final Map<String, dynamic>? countDetails;
  final Map<String, dynamic>? clusters;
  final String? processedImageUrl;

  AnalysisResult({
    required this.purity,
    required this.impurities,
    required this.defects,
    required this.classification,
    required this.totalEstimated,
    this.backgroundType,
    this.areaStats,
    this.countDetails,
    this.clusters,
    this.processedImageUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'purity': purity,
      'impurities': impurities,
      'defects': defects,
      'classification': classification,
      'totalEstimated': totalEstimated,
      'backgroundType': backgroundType,
      'areaStats': areaStats,
      'countDetails': countDetails,
      'clusters': clusters,
      'processedImageUrl': processedImageUrl,
    };
  }

  static AnalysisResult fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      purity: (json['purity'] ?? 0).toDouble(),
      impurities: (json['impurities'] ?? 0).toDouble(),
      defects: (json['defects'] ?? 0).toDouble(),
      classification: json['classification'] ?? '',
      totalEstimated: json['totalEstimated'] ?? 0,
      backgroundType: json['backgroundType'],
      areaStats: json['areaStats'] != null
          ? Map<String, dynamic>.from(json['areaStats'])
          : null,
      countDetails: json['countDetails'] != null
          ? Map<String, dynamic>.from(json['countDetails'])
          : null,
      clusters: json['clusters'] != null
          ? Map<String, dynamic>.from(json['clusters'])
          : null,
      processedImageUrl: json['processedImageUrl'],
    );
  }
}
