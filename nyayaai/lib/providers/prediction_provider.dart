import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/api_service.dart';
import '../services/hive_service.dart';
import '../models/case_input.dart';
import '../models/prediction_result.dart';

// Prediction state
class PredictionState {
  final bool            isLoading;
  final PredictionResult? result;
  final CaseInput?      input;
  final String?         error;

  const PredictionState({
    this.isLoading = false,
    this.result,
    this.input,
    this.error,
  });

  PredictionState copyWith({
    bool?             isLoading,
    PredictionResult? result,
    CaseInput?        input,
    String?           error,
  }) => PredictionState(
    isLoading: isLoading ?? this.isLoading,
    result:    result    ?? this.result,
    input:     input     ?? this.input,
    error:     error,
  );
}

class PredictionNotifier extends StateNotifier<PredictionState> {
  final ApiService  _api;
  final HiveService _hive;

  PredictionNotifier(this._api, this._hive) : super(const PredictionState());

  Future<void> predict(CaseInput input) async {
    state = const PredictionState(isLoading: true);
    try {
      final result = await _api.predict(input);
      await _hive.savePrediction(input, result);
      state = PredictionState(result: result, input: input);
    } catch (e) {
      state = PredictionState(error: e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void reset() => state = const PredictionState();
}

final predictionProvider =
    StateNotifierProvider<PredictionNotifier, PredictionState>((ref) {
  return PredictionNotifier(
    ref.read(apiServiceProvider),
    ref.read(hiveServiceProvider),
  );
});
