import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/hive_service.dart';
import '../../data/local/tamil_letter_data.dart';
import '../../data/models/progress_model.dart';
import '../../domain/entities/letter_entity.dart';
import '../../domain/entities/module_entity.dart';

// ─────────────────────────────────────────────
//  ProgressNotifier – manages all lesson state
// ─────────────────────────────────────────────
class ProgressNotifier extends Notifier<ProgressModel> {
  @override
  ProgressModel build() => HiveService.getProgress();

  /// Mark a lesson completed with an accuracy score
  Future<void> completeLesson(String lessonId, double accuracy) async {
    final progress = state;

    // Update accuracy (keep best score)
    final existing = progress.accuracyMap[lessonId] ?? 0;
    progress.accuracyMap[lessonId] = accuracy > existing ? accuracy : existing;

    // Increment attempt counter every time (win or retry)
    progress.attemptMap[lessonId] =
        (progress.attemptMap[lessonId] ?? 0) + 1;

    // Add to completed if not already there
    if (!progress.completedLessons.contains(lessonId)) {
      progress.completedLessons.add(lessonId);
      // Award stars
      progress.totalStars += _starsForAccuracy(accuracy);
    }

    // Unlock next lesson
    final letter = TamilLetterData.getLetterById(lessonId);
    if (letter != null) {
      final moduleLetters = letter.moduleIndex == 0
          ? TamilLetterData.uyirLetters
          : TamilLetterData.meiLetters;
      final currentIndex = moduleLetters.indexWhere((l) => l.id == lessonId);
      if (currentIndex >= 0 && currentIndex + 1 < moduleLetters.length) {
        final nextId = moduleLetters[currentIndex + 1].id;
        if (!progress.unlockedLessons.contains(nextId)) {
          progress.unlockedLessons.add(nextId);
        }
      }
    }

    // Badge every 5 completed lessons
    progress.badgesEarned = progress.completedLessons.length ~/ 5;

    await HiveService.saveProgress(progress);
    state = ProgressModel(
      totalStars: progress.totalStars,
      completedLessons: List.from(progress.completedLessons),
      unlockedLessons: List.from(progress.unlockedLessons),
      accuracyMap: Map.from(progress.accuracyMap),
      totalPracticeSeconds: progress.totalPracticeSeconds,
      badgesEarned: progress.badgesEarned,
      soundEnabled: progress.soundEnabled,
      animationsEnabled: progress.animationsEnabled,
      largeFontEnabled: progress.largeFontEnabled,
      attemptMap: Map.from(progress.attemptMap),
    );
  }

  Future<void> addPracticeTime(int seconds) async {
    final p = state;
    p.totalPracticeSeconds += seconds;
    await HiveService.saveProgress(p);
    state = _copyState(p);
  }

  Future<void> toggleSound() async {
    final p = state;
    p.soundEnabled = !p.soundEnabled;
    await HiveService.saveProgress(p);
    state = _copyState(p);
  }

  Future<void> toggleAnimations() async {
    final p = state;
    p.animationsEnabled = !p.animationsEnabled;
    await HiveService.saveProgress(p);
    state = _copyState(p);
  }

  Future<void> toggleLargeFont() async {
    final p = state;
    p.largeFontEnabled = !p.largeFontEnabled;
    await HiveService.saveProgress(p);
    state = _copyState(p);
  }

  Future<void> resetProgress() async {
    final box = HiveService.progressBox;
    await box.clear();
    state = ProgressModel(); // fresh state
    await HiveService.saveProgress(state);
  }

  int _starsForAccuracy(double acc) {
    if (acc >= 90) return 3;
    if (acc >= 75) return 2;
    if (acc >= 60) return 1;
    return 0;
  }

  ProgressModel _copyState(ProgressModel p) => ProgressModel(
        totalStars: p.totalStars,
        completedLessons: List.from(p.completedLessons),
        unlockedLessons: List.from(p.unlockedLessons),
        accuracyMap: Map.from(p.accuracyMap),
        totalPracticeSeconds: p.totalPracticeSeconds,
        badgesEarned: p.badgesEarned,
        soundEnabled: p.soundEnabled,
        animationsEnabled: p.animationsEnabled,
        largeFontEnabled: p.largeFontEnabled,
        attemptMap: Map.from(p.attemptMap),
      );
}

// ─────────────────────────────────────────────
//  Providers
// ─────────────────────────────────────────────
final progressProvider =
    NotifierProvider<ProgressNotifier, ProgressModel>(ProgressNotifier.new);

// All modules
final modulesProvider = Provider<List<ModuleEntity>>(
  (_) => TamilLetterData.modules,
);

// Letters for a given module
final moduleLettersProvider =
    Provider.family<List<LetterEntity>, String>((_, moduleId) {
  return TamilLetterData.getLettersForModule(moduleId);
});

// Single letter
final letterProvider =
    Provider.family<LetterEntity?, String>((_, id) {
  return TamilLetterData.getLetterById(id);
});
