package com.tracenest.backend;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * TraceNest Backend – Spring Boot entry point.
 *
 * Run with:  .\mvnw.cmd spring-boot:run
 * DB console: http://localhost:8080/h2-console  (JDBC URL: jdbc:h2:file:./tracenest-db)
 */
@SpringBootApplication
public class BackendApplication {

    public static void main(String[] args) {
        SpringApplication.run(BackendApplication.class, args);
    }
}
