package com.tracenest.backend.dto;

/**
 * Generic API response wrapper.
 * success: true/false
 * message: human-readable description
 * data:    optional payload (token, profile info, stats, etc.)
 */
public record ApiResponse<T>(boolean success, String message, T data) {

    public static <T> ApiResponse<T> ok(String message, T data) {
        return new ApiResponse<>(true, message, data);
    }

    public static <T> ApiResponse<T> error(String message) {
        return new ApiResponse<>(false, message, null);
    }
}
