import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/constants/app_constants.dart';
import '../models/prediction_record.dart';
import '../models/prediction_result.dart';
import '../models/case_input.dart';

final hiveServiceProvider = Provider<HiveService>((ref) => HiveService());

class HiveService {
  Box<PredictionRecord> get _box =>
      Hive.box<PredictionRecord>(AppConstants.predictionsBox);

  static const _uuid = Uuid();

  List<PredictionRecord> getAll() {
    return _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> savePrediction(CaseInput input, PredictionResult result) async {
    final record = PredictionRecord(
      id:          _uuid.v4(),
      firNumber:   input.firNumber,
      crimeType:   input.crimeType,
      severity:    input.severity,
      age:         input.age,
      gender:      input.gender,
      priorCases:  input.priorCases,
      prediction:  result.prediction,
      probability: result.probability,
      confidence:  result.confidence,
      topFactors:  result.topFactors,
      explanation: result.explanation,
      createdAt:   DateTime.now(),
      state:       input.state,
      riskLevel:   result.riskLevel,
    );
    await _box.add(record);
  }

  Future<void> deleteRecord(int hiveKey) async {
    await _box.delete(hiveKey);
  }

  Future<void> clearAll() async {
    await _box.clear();
  }

  List<PredictionRecord> search(String query) {
    final q = query.toLowerCase();
    return _box.values
        .where((r) =>
            r.firNumber.toLowerCase().contains(q) ||
            r.crimeType.toLowerCase().contains(q) ||
            r.prediction.toLowerCase().contains(q) ||
            r.state.toLowerCase().contains(q))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }
}
