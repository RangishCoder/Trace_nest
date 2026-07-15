import 'package:hive/hive.dart';

part 'progress_model.g.dart';

// ─────────────────────────────────────────────
//  ProgressModel – persisted via Hive
// ─────────────────────────────────────────────
@HiveType(typeId: 0)
class ProgressModel extends HiveObject {
  @HiveField(0)
  int totalStars;

  @HiveField(1)
  List<String> completedLessons;

  @HiveField(2)
  List<String> unlockedLessons;

  @HiveField(3)
  Map<String, double> accuracyMap; // lessonId → accuracy (0–100)

  @HiveField(4)
  int totalPracticeSeconds;

  @HiveField(5)
  int badgesEarned;

  @HiveField(6)
  bool soundEnabled;

  @HiveField(7)
  bool animationsEnabled;

  @HiveField(8)
  bool largeFontEnabled;

  @HiveField(9)
  Map<String, int> attemptMap; // lessonId → total attempt count

  ProgressModel({
    this.totalStars = 0,
    List<String>? completedLessons,
    List<String>? unlockedLessons,
    Map<String, double>? accuracyMap,
    this.totalPracticeSeconds = 0,
    this.badgesEarned = 0,
    this.soundEnabled = true,
    this.animationsEnabled = true,
    this.largeFontEnabled = false,
    Map<String, int>? attemptMap,
  })  : completedLessons = completedLessons ?? [],
        unlockedLessons = unlockedLessons ?? ['a', 'k'], // first lesson of each module always unlocked
        accuracyMap = accuracyMap ?? {},
        attemptMap = attemptMap ?? {};

  /// Stars for a specific lesson (0, 1, 2, or 3)
  int starsForLesson(String lessonId) {
    final acc = accuracyMap[lessonId];
    if (acc == null) return 0;
    if (acc >= 90) return 3;
    if (acc >= 75) return 2;
    if (acc >= 60) return 1;
    return 0;
  }

  double get averageAccuracy {
    if (accuracyMap.isEmpty) return 0;
    final total = accuracyMap.values.fold(0.0, (a, b) => a + b);
    return total / accuracyMap.length;
  }
}
