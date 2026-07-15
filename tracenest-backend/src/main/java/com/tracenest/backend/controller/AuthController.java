package com.tracenest.backend.controller;

import com.tracenest.backend.dto.ApiResponse;
import com.tracenest.backend.dto.LoginRequest;
import com.tracenest.backend.dto.RegisterRequest;
import com.tracenest.backend.model.Profile;
import com.tracenest.backend.model.User;
import com.tracenest.backend.repository.ProfileRepository;
import com.tracenest.backend.repository.UserRepository;
import jakarta.validation.Valid;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

/**
 * Authentication endpoints for parent accounts.
 *
 * POST /api/auth/register  – create account
 * POST /api/auth/login     – log in, receive auth token
 * POST /api/auth/profile   – create a child profile (requires token)
 * GET  /api/auth/profiles  – list child profiles (requires token)
 */
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    private static final Logger log = LoggerFactory.getLogger(AuthController.class);

    private final UserRepository userRepo;
    private final ProfileRepository profileRepo;
    private final PasswordEncoder passwordEncoder;

    public AuthController(UserRepository userRepo,
                          ProfileRepository profileRepo,
                          PasswordEncoder passwordEncoder) {
        this.userRepo = userRepo;
        this.profileRepo = profileRepo;
        this.passwordEncoder = passwordEncoder;
    }

    // ── Register ──────────────────────────────────────────────────────────────

    @PostMapping("/register")
    public ResponseEntity<ApiResponse<Map<String, Object>>> register(
            @Valid @RequestBody RegisterRequest req) {

        if (userRepo.existsByEmail(req.email())) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(ApiResponse.error("Email already registered"));
        }

        User user = new User(req.email(), passwordEncoder.encode(req.password()));
        user.setAuthToken(UUID.randomUUID().toString());
        userRepo.save(user);
        log.info("New parent registered: {}", req.email());

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Registration successful", Map.of(
                        "userId", user.getId(),
                        "token", user.getAuthToken()
                )));
    }

    // ── Login ─────────────────────────────────────────────────────────────────

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<Map<String, Object>>> login(
            @Valid @RequestBody LoginRequest req) {

        User user = userRepo.findByEmail(req.email()).orElse(null);

        if (user == null || !passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(ApiResponse.error("Invalid email or password"));
        }

        // Rotate token on every login for basic security
        user.setAuthToken(UUID.randomUUID().toString());
        userRepo.save(user);
        log.info("Parent logged in: {}", req.email());

        List<Map<String, Object>> profiles = profileRepo.findByUserId(user.getId())
                .stream()
                .map(p -> Map.<String, Object>of(
                        "id", p.getId(),
                        "name", p.getName(),
                        "avatar", p.getAvatar() != null ? p.getAvatar() : ""
                ))
                .toList();

        return ResponseEntity.ok(ApiResponse.ok("Login successful", Map.of(
                "userId", user.getId(),
                "token", user.getAuthToken(),
                "profiles", profiles
        )));
    }

    // ── Create child profile ──────────────────────────────────────────────────

    @PostMapping("/profile")
    public ResponseEntity<ApiResponse<Map<String, Object>>> createProfile(
            @RequestHeader("Authorization") String token,
            @RequestBody Map<String, String> body) {

        User user = resolveUser(token);
        if (user == null) return unauthorized();

        String name = body.getOrDefault("name", "Child");
        String avatar = body.getOrDefault("avatar", "🐣");

        Profile profile = new Profile(user, name, avatar);
        profileRepo.save(profile);
        log.info("New child profile '{}' created for user {}", name, user.getEmail());

        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Profile created", Map.of(
                        "profileId", profile.getId(),
                        "name", profile.getName(),
                        "avatar", profile.getAvatar()
                )));
    }

    // ── List child profiles ───────────────────────────────────────────────────

    @GetMapping("/profiles")
    public ResponseEntity<ApiResponse<List<Map<String, Object>>>> listProfiles(
            @RequestHeader("Authorization") String token) {

        User user = resolveUser(token);
        if (user == null) return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ApiResponse.error("Invalid or missing token"));

        List<Map<String, Object>> profiles = profileRepo.findByUserId(user.getId())
                .stream()
                .map(p -> Map.<String, Object>of(
                        "id", p.getId(),
                        "name", p.getName(),
                        "avatar", p.getAvatar() != null ? p.getAvatar() : ""
                ))
                .toList();

        return ResponseEntity.ok(ApiResponse.ok("OK", profiles));
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    private User resolveUser(String token) {
        if (token == null || token.isBlank()) return null;
        // Support "Bearer <token>" header format
        String raw = token.startsWith("Bearer ") ? token.substring(7) : token;
        return userRepo.findByAuthToken(raw).orElse(null);
    }

    @SuppressWarnings("unchecked")
    private <T> ResponseEntity<ApiResponse<T>> unauthorized() {
        return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                .body(ApiResponse.error("Invalid or missing token"));
    }
}
