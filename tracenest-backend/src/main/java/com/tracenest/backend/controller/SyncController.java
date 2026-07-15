package com.tracenest.backend.controller;

import com.tracenest.backend.dto.ActivityLogDto;
import com.tracenest.backend.dto.ApiResponse;
import com.tracenest.backend.model.ActivityLog;
import com.tracenest.backend.model.Profile;
import com.tracenest.backend.model.User;
import com.tracenest.backend.repository.ActivityLogRepository;
import com.tracenest.backend.repository.ProfileRepository;
import com.tracenest.backend.repository.UserRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.Instant;
import java.util.List;
import java.util.Map;

/**
 * Receives batched activity log uploads from the Flutter app.
 *
 * POST /api/sync/activity      – upload a list of tracing session records
 * POST /api/sync/activity/one  – upload a single tracing session record
 */
@RestController
@RequestMapping("/api/sync")
public class SyncController {

    private static final Logger log = LoggerFactory.getLogger(SyncController.class);

    private final UserRepository userRepo;
    private final ProfileRepository profileRepo;
    private final ActivityLogRepository logRepo;

    public SyncController(UserRepository userRepo,
                          ProfileRepository profileRepo,
                          ActivityLogRepository logRepo) {
        this.userRepo = userRepo;
        this.profileRepo = profileRepo;
        this.logRepo = logRepo;
    }

    // ── Batch upload ──────────────────────────────────────────────────────────

    @PostMapping("/activity")
    public ResponseEntity<ApiResponse<Map<String, Integer>>> syncBatch(
            @RequestHeader("Authorization") String token,
            @RequestBody List<ActivityLogDto> dtos) {

        User user = resolveUser(token);
        if (user == null) return unauthorized();

        int saved = 0;
        for (ActivityLogDto dto : dtos) {
            Profile profile = profileRepo.findById(dto.profileId()).orElse(null);
            if (profile == null || !profile.getUser().getId().equals(user.getId())) {
                log.warn("Skipping log – profile {} not owned by user {}", dto.profileId(), user.getId());
                continue;
            }
            ActivityLog entry = new ActivityLog(
                    profile,
                    dto.lessonId(),
                    dto.accuracy(),
                    dto.durationSeconds(),
                    dto.completed(),
                    dto.timestamp() != null ? dto.timestamp() : Instant.now()
            );
            logRepo.save(entry);
            saved++;
        }

        log.info("Synced {} activity log(s) for user {}", saved, user.getId());
        return ResponseEntity.ok(ApiResponse.ok("Synced successfully", Map.of("saved", saved)));
    }

    // ── Single upload ─────────────────────────────────────────────────────────

    @PostMapping("/activity/one")
    public ResponseEntity<ApiResponse<Map<String, Long>>> syncOne(
            @RequestHeader("Authorization") String token,
            @RequestBody ActivityLogDto dto) {

        User user = resolveUser(token);
        if (user == null) return unauthorized();

        Profile profile = profileRepo.findById(dto.profileId()).orElse(null);
        if (profile == null || !profile.getUser().getId().equals(user.getId())) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(ApiResponse.error("Profile not found or not owned by this account"));
        }

        ActivityLog entry = new ActivityLog(
                profile,
                dto.lessonId(),
                dto.accuracy(),
                dto.durationSeconds(),
                dto.completed(),
                dto.timestamp() != null ? dto.timestamp() : Instant.now()
        );
        logRepo.save(entry);

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Saved", Map.of("logId", entry.getId())));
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
