import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/pest_record_model.dart';

class PestNotifier extends StateNotifier<List<PestRecord>> {
  PestNotifier() : super([]);

  void addRecord(PestRecord record) {
    state = [record, ...state]; // Add to top
  }

  void removeRecord(String id) {
    state = state.where((r) => r.id != id).toList();
  }
}

final pestListProvider = StateNotifierProvider<PestNotifier, List<PestRecord>>(
  (ref) => PestNotifier(),
);