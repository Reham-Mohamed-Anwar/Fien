
package com.fien.backend.admin;

import org.junit.jupiter.api.Test;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import static org.junit.jupiter.api.Assertions.*;

class AdminPasswordHashTest {

    @Test
    void generateAdminPasswordHash() {

        String testPassword = "TestPassword123!";

        BCryptPasswordEncoder encoder =
                new BCryptPasswordEncoder();

        String hash = encoder.encode(testPassword);

        assertNotNull(hash);
        assertNotEquals(testPassword, hash);
        assertTrue(encoder.matches(testPassword, hash));
    }
}
