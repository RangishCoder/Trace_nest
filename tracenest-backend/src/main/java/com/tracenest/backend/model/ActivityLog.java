package com.tracenest.backend.model;

import jakarta.persistence.*;

import java.time.Instant;

/**
 * One tracing session record.
 * Stores which lesson was practiced, accuracy score, duration, and timestamp.
 * Used for the parent activity monitoring dashboard.
 */
@Entity
@Table(name = "activity_logs")
public class ActivityLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "profile_id", nullable = false)
    private Profile profile;

    /** e.g. "a", "aa", "k", "ka" – matches the lessonId in the Flutter app */
    @Column(nullable = false)
    private String lessonId;

    /** 0.0 – 100.0 */
    @Column(nullable = false)
    private double accuracy;

    /** Total seconds the child spent in the tracing session */
    @Column(nullable = false)
    private int durationSeconds;

    /** True when the session ended with ≥ 1 star */
    @Column(nullable = false)
    private boolean completed;

    @Column(nullable = false)
    private Instant timestamp = Instant.now();

    // ── Constructors ──────────────────────────────────────────────────────────

    public ActivityLog() {}

    public ActivityLog(Profile profile, String lessonId, double accuracy,
                       int durationSeconds, boolean completed, Instant timestamp) {
        this.profile = profile;
        this.lessonId = lessonId;
        this.accuracy = accuracy;
        this.durationSeconds = durationSeconds;
        this.completed = completed;
        this.timestamp = timestamp;
    }

    // ── Getters & Setters ─────────────────────────────────────────────────────

    public Long getId() { return id; }

    public Profile getProfile() { return profile; }
    public void setProfile(Profile profile) { this.profile = profile; }

    public String getLessonId() { return lessonId; }
    public void setLessonId(String lessonId) { this.lessonId = lessonId; }

    public double getAccuracy() { return accuracy; }
    public void setAccuracy(double accuracy) { this.accuracy = accuracy; }

    public int getDurationSeconds() { return durationSeconds; }
    public void setDurationSeconds(int durationSeconds) { this.durationSeconds = durationSeconds; }

    public boolean isCompleted() { return completed; }
    public void setCompleted(boolean completed) { this.completed = completed; }

    public Instant getTimestamp() { return timestamp; }
    public void setTimestamp(Instant timestamp) { this.timestamp = timestamp; }
}
