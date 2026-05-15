class PredictionResult {
  final String prediction;       // 'Approved' | 'Rejected'
  final double probability;      // 0.0 – 1.0
  final String confidence;       // Very High | High | Moderate | Low
  final String riskLevel;        // Low | Medium | High | Critical
  final List<String> topFactors;
  final String explanation;
  final Map<String, double> featureImportance;
  final Map<String, dynamic> computedFeatures;

  const PredictionResult({
    required this.prediction,
    required this.probability,
    required this.confidence,
    required this.riskLevel,
    required this.topFactors,
    required this.explanation,
    required this.featureImportance,
    required this.computedFeatures,
  });

  bool get isApproved => prediction == 'Approved';
  double get probabilityPercent => probability * 100;

  factory PredictionResult.fromJson(Map<String, dynamic> json) {
    return PredictionResult(
      prediction:  json['prediction'] as String,
      probability: (json['probability'] as num).toDouble(),
      confidence:  json['confidence']  as String,
      riskLevel:   json['risk_level']  as String,
      topFactors:  List<String>.from(json['top_factors'] ?? []),
      explanation: json['explanation'] as String,
      featureImportance: Map<String, double>.from(
        (json['feature_importance'] as Map<String, dynamic>? ?? {})
            .map((k, v) => MapEntry(k, (v as num).toDouble())),
      ),
      computedFeatures: Map<String, dynamic>.from(
        json['computed_features'] ?? {},
      ),
    );
  }
}
