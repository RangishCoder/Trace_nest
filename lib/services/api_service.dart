import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  ApiService – HTTP client for the TraceNest Java backend.
//
//  Base URL points to localhost:8080 during development.
//  Change [baseUrl] to your deployed server address for production.
// ─────────────────────────────────────────────────────────────────────────────

class ApiService {
  ApiService._();

  static const String baseUrl = 'http://localhost:8080';

  // ── Prefs keys ─────────────────────────────────────────────────────────────
  static const _keyToken = 'auth_token';
  static const _keyUserId = 'user_id';
  static const _keyProfileId = 'profile_id';

  // ── Token helpers ──────────────────────────────────────────────────────────

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  static Future<void> saveSession({
    required String token,
    required int userId,
    required int profileId,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setInt(_keyUserId, userId);
    await prefs.setInt(_keyProfileId, profileId);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUserId);
    await prefs.remove(_keyProfileId);
  }

  static Future<int?> getSavedProfileId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyProfileId);
  }

  static Future<bool> isLoggedIn() async => (await getToken()) != null;

  // ── Auth ───────────────────────────────────────────────────────────────────

  /// Register a new parent account.
  /// Returns {token, userId} or throws on failure.
  static Future<Map<String, dynamic>> register(
      String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (!body['success']) throw Exception(body['message']);
    return body['data'] as Map<String, dynamic>;
  }

  /// Login with email + password.
  /// Returns {token, userId, profiles} or throws on failure.
  static Future<Map<String, dynamic>> login(
      String email, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (!body['success']) throw Exception(body['message']);
    return body['data'] as Map<String, dynamic>;
  }

  /// Create a child profile linked to the logged-in parent account.
  static Future<Map<String, dynamic>> createProfile(
      String name, String avatar) async {
    final token = await getToken();
    final res = await http.post(
      Uri.parse('$baseUrl/api/auth/profile'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'name': name, 'avatar': avatar}),
    );
    final body = jsonDecode(res.body) as Map<String, dynamic>;
    if (!body['success']) throw Exception(body['message']);
    return body['data'] as Map<String, dynamic>;
  }

  // ── Sync ───────────────────────────────────────────────────────────────────

  /// Upload a single activity log entry to the backend.
  /// [profileId] is the server-assigned ID from login/createProfile.
  static Future<bool> uploadActivityLog({
    required int profileId,
    required String lessonId,
    required double accuracy,
    required int durationSeconds,
    required bool completed,
  }) async {
    final token = await getToken();
    if (token == null) return false;

    try {
      final res = await http.post(
        Uri.parse('$baseUrl/api/sync/activity/one'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'profileId': profileId,
          'lessonId': lessonId,
          'accuracy': accuracy,
          'durationSeconds': durationSeconds,
          'completed': completed,
          'timestamp': DateTime.now().toUtc().toIso8601String(),
        }),
      ).timeout(const Duration(seconds: 8));

      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return body['success'] == true;
    } catch (_) {
      // Network error — caller should queue for retry
      return false;
    }
  }

  // ── Reports ────────────────────────────────────────────────────────────────

  /// Fetch summary stats for the parent dashboard.
  static Future<Map<String, dynamic>?> fetchSummary(int profileId) async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/report/summary/$profileId'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return body['success'] == true ? body['data'] as Map<String, dynamic> : null;
    } catch (_) {
      return null;
    }
  }

  /// Fetch recent activity logs for the parent dashboard.
  static Future<List<dynamic>?> fetchRecentLogs(int profileId,
      {int limit = 20}) async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/report/logs/$profileId?limit=$limit'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return body['success'] == true ? body['data'] as List<dynamic> : null;
    } catch (_) {
      return null;
    }
  }

  /// Fetch last 7 days of activity for the weekly chart.
  static Future<List<dynamic>?> fetchWeeklyActivity(int profileId) async {
    final token = await getToken();
    if (token == null) return null;
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/api/report/weekly/$profileId'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 8));
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      return body['success'] == true ? body['data'] as List<dynamic> : null;
    } catch (_) {
      return null;
    }
  }
}
