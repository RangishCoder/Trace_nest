package com.tracenest.backend.controller;

import com.tracenest.backend.dto.ApiResponse;
import com.tracenest.backend.model.ActivityLog;
import com.tracenest.backend.model.User;
import com.tracenest.backend.repository.ActivityLogRepository;
import com.tracenest.backend.repository.UserRepository;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;

/**
 * Reports and analytics for the Parent Dashboard.
 *
 * GET /api/report/summary/{profileId}   – total stats (stars, time, accuracy)
 * GET /api/report/logs/{profileId}      – recent activity logs
 * GET /api/report/weekly/{profileId}    – last 7 days of activity
 */
@RestController
@RequestMapping("/api/report")
public class ReportController {

    private final UserRepository userRepo;
    private final ActivityLogRepository logRepo;

    public ReportController(UserRepository userRepo, ActivityLogRepository logRepo) {
        this.userRepo = userRepo;
        this.logRepo = logRepo;
    }

    // ── Summary stats ─────────────────────────────────────────────────────────

    @GetMapping("/summary/{profileId}")
    public ResponseEntity<ApiResponse<Map<String, Object>>> summary(
            @RequestHeader("Authorization") String token,
            @PathVariable Long profileId) {

        if (resolveUser(token) == null) return unauthorized();

        int totalSeconds = logRepo.sumDurationByProfileId(profileId);
        double avgAccuracy = logRepo.avgAccuracyByProfileId(profileId);
        List<ActivityLog> logs = logRepo.findByProfileIdOrderByTimestampDesc(profileId);
        long completedCount = logs.stream().filter(ActivityLog::isCompleted).count();
        long totalSessions = logs.size();

        return ResponseEntity.ok(ApiResponse.ok("Summary", Map.of(
                "totalPracticeSeconds", totalSeconds,
                "averageAccuracy", Math.round(avgAccuracy * 10.0) / 10.0,
                "completedLessons", completedCount,
                "totalSessions", totalSessions,
                "practiceMinutes", totalSeconds / 60
        )));
    }

    // ── Recent logs ───────────────────────────────────────────────────────────

    @GetMapping("/logs/{profileId}")
    public ResponseEntity<ApiResponse<List<Map<String, Object>>>> recentLogs(
            @RequestHeader("Authorization") String token,
            @PathVariable Long profileId,
            @RequestParam(defaultValue = "20") int limit) {

        if (resolveUser(token) == null) return unauthorized();

        List<Map<String, Object>> result = logRepo
                .findByProfileIdOrderByTimestampDesc(profileId)
                .stream()
                .limit(limit)
                .map(l -> Map.<String, Object>of(
                        "lessonId", l.getLessonId(),
                        "accuracy", l.getAccuracy(),
                        "durationSeconds", l.getDurationSeconds(),
                        "completed", l.isCompleted(),
                        "timestamp", l.getTimestamp().toString()
                ))
                .toList();

        return ResponseEntity.ok(ApiResponse.ok("Recent logs", result));
    }

    // ── Weekly activity (last 7 days) ─────────────────────────────────────────

    @GetMapping("/weekly/{profileId}")
    public ResponseEntity<ApiResponse<List<Map<String, Object>>>> weekly(
            @RequestHeader("Authorization") String token,
            @PathVariable Long profileId) {

        if (resolveUser(token) == null) return unauthorized();

        Instant now = Instant.now();
        Instant sevenDaysAgo = now.minus(7, ChronoUnit.DAYS);

        List<Map<String, Object>> result = logRepo
                .findByProfileIdAndTimeRange(profileId, sevenDaysAgo, now)
                .stream()
                .map(l -> Map.<String, Object>of(
                        "lessonId", l.getLessonId(),
                        "accuracy", l.getAccuracy(),
                        "durationSeconds", l.getDurationSeconds(),
                        "completed", l.isCompleted(),
                        "timestamp", l.getTimestamp().toString()
                ))
                .toList();

        return ResponseEntity.ok(ApiResponse.ok("Weekly activity", result));
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    private User resolveUser(String token) {
        if (token == null || token.isBlank()) return null;
        String raw = token.startsWith("Bearer ") ? token.substring(7) : token;
        return userRepo.findByAuthToken(raw).orElse(null);
    }

    @SuppressWarnings("unchecked")
    private <T> ResponseEntity<ApiResponse<T>> unauthorized() {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ApiResponse.error("Invalid or missing token"));
    }
}
