import 'package:hive_flutter/hive_flutter.dart';
import '../models/progress_model.dart';

// ─────────────────────────────────────────────
//  HiveService – initialise and open all boxes
// ─────────────────────────────────────────────
class HiveService {
  static const String _progressBoxName = 'progress';

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(ProgressModelAdapter());
    await Hive.openBox<ProgressModel>(_progressBoxName);
  }

  static Box<ProgressModel> get progressBox =>
      Hive.box<ProgressModel>(_progressBoxName);

  /// Get or create the single progress record
  static ProgressModel getProgress() {
    final box = progressBox;
    if (box.isEmpty) {
      final initial = ProgressModel();
      box.add(initial);
      return initial;
    }
    return box.getAt(0)!;
  }

  static Future<void> saveProgress(ProgressModel progress) async {
    final box = progressBox;
    if (box.isEmpty) {
      await box.add(progress);
    } else {
      await box.putAt(0, progress);
    }
  }
}
