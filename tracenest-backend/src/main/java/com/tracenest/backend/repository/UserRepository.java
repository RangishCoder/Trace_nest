package com.tracenest.backend.repository;

import com.tracenest.backend.model.User;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    Optional<User> findByAuthToken(String authToken);
    boolean existsByEmail(String email);
}
