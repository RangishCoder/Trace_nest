package com.tracenest.backend.dto;

import java.time.Instant;

/**
 * Sent by the Flutter app when uploading a completed tracing session.
 * profileId: the ID returned at login / profile creation.
 * timestamp: ISO-8601 string of when the session ended on device.
 */
public record ActivityLogDto(
        Long profileId,
        String lessonId,
        double accuracy,
        int durationSeconds,
        boolean completed,
        Instant timestamp
) {}
