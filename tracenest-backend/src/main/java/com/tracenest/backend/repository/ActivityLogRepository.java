package com.tracenest.backend.repository;

import com.tracenest.backend.model.ActivityLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;

public interface ActivityLogRepository extends JpaRepository<ActivityLog, Long> {

    List<ActivityLog> findByProfileIdOrderByTimestampDesc(Long profileId);

    /** All logs for a profile within a time range (for weekly/monthly charts). */
    @Query("SELECT a FROM ActivityLog a WHERE a.profile.id = :profileId " +
           "AND a.timestamp >= :from AND a.timestamp <= :to ORDER BY a.timestamp ASC")
    List<ActivityLog> findByProfileIdAndTimeRange(
            @Param("profileId") Long profileId,
            @Param("from") Instant from,
            @Param("to") Instant to);

    /** Total practice seconds for a profile. */
    @Query("SELECT COALESCE(SUM(a.durationSeconds), 0) FROM ActivityLog a WHERE a.profile.id = :profileId")
    int sumDurationByProfileId(@Param("profileId") Long profileId);

    /** Average accuracy across all sessions for a profile. */
    @Query("SELECT COALESCE(AVG(a.accuracy), 0) FROM ActivityLog a WHERE a.profile.id = :profileId")
    double avgAccuracyByProfileId(@Param("profileId") Long profileId);
}
