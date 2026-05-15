import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/hive_service.dart';
import '../models/prediction_record.dart';

final historyProvider =
    StateNotifierProvider<HistoryNotifier, List<PredictionRecord>>((ref) {
  return HistoryNotifier(ref.read(hiveServiceProvider));
});

class HistoryNotifier extends StateNotifier<List<PredictionRecord>> {
  final HiveService _hive;

  HistoryNotifier(this._hive) : super([]) {
    load();
  }

  void load() {
    state = _hive.getAll();
  }

  void search(String query) {
    state = query.isEmpty ? _hive.getAll() : _hive.search(query);
  }

  Future<void> delete(int key) async {
    await _hive.deleteRecord(key);
    load();
  }

  Future<void> clearAll() async {
    await _hive.clearAll();
    state = [];
  }
}
