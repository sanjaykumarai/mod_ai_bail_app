// GENERATED CODE - Run: flutter packages pub run build_runner build
import 'package:hive/hive.dart';

part 'prediction_record.g.dart';

@HiveType(typeId: 0)
class PredictionRecord extends HiveObject {
  @HiveField(0) final String id;
  @HiveField(1) final String firNumber;
  @HiveField(2) final String crimeType;
  @HiveField(3) final String severity;
  @HiveField(4) final int    age;
  @HiveField(5) final String gender;
  @HiveField(6) final int    priorCases;
  @HiveField(7) final String prediction;       // 'Approved' | 'Rejected'
  @HiveField(8) final double probability;
  @HiveField(9) final String confidence;
  @HiveField(10) final List<String> topFactors;
  @HiveField(11) final String explanation;
  @HiveField(12) final DateTime createdAt;
  @HiveField(13) final String state;
  @HiveField(14) final String riskLevel;

  PredictionRecord({
    required this.id,
    required this.firNumber,
    required this.crimeType,
    required this.severity,
    required this.age,
    required this.gender,
    required this.priorCases,
    required this.prediction,
    required this.probability,
    required this.confidence,
    required this.topFactors,
    required this.explanation,
    required this.createdAt,
    required this.state,
    required this.riskLevel,
  });
}
