import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  SyncService – uploads completed tracing sessions to the Java backend.
//
//  Call [syncSession] immediately after a lesson completes.
//  If the device is offline or the user is not logged in, the call is silently
//  skipped — local Hive data is always the source of truth.
// ─────────────────────────────────────────────────────────────────────────────

class SyncService {
  SyncService._();

  static const _keyPendingCount = 'pending_sync_count';

  /// Upload one tracing session.
  /// Silently swallows errors so the app never crashes on network issues.
  static Future<void> syncSession({
    required String lessonId,
    required double accuracy,
    required int durationSeconds,
    required bool completed,
  }) async {
    // Skip sync if user is not logged in
    if (!await ApiService.isLoggedIn()) return;

    final profileId = await ApiService.getSavedProfileId();
    if (profileId == null) return;

    final ok = await ApiService.uploadActivityLog(
      profileId: profileId,
      lessonId: lessonId,
      accuracy: accuracy,
      durationSeconds: durationSeconds,
      completed: completed,
    );

    if (!ok) {
      // Track how many failed uploads happened (for future retry logic)
      final prefs = await SharedPreferences.getInstance();
      final count = prefs.getInt(_keyPendingCount) ?? 0;
      await prefs.setInt(_keyPendingCount, count + 1);
    }
  }

  /// Returns the count of failed uploads pending retry.
  static Future<int> pendingCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyPendingCount) ?? 0;
  }

  /// Reset the pending counter (call after a successful batch retry).
  static Future<void> clearPending() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyPendingCount);
  }
}
