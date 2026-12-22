
package com.fien.backend.admin;

import org.junit.jupiter.api.Disabled;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.security.crypto.password.PasswordEncoder;

import static org.junit.jupiter.api.Assertions.*;

@Disabled("Manual admin account creation - not an automated test")
@SpringBootTest
class AdminAccountCreationTest {

    @Autowired
    private AdminRepository adminRepository;

    @Autowired
    private PasswordEncoder passwordEncoder;

    @Test
    void createAboubakrAdmin() {
        String password = System.getenv("FIEN_ADMIN_RESET_PASSWORD");

        assertNotNull(password, "Password environment variable is missing.");
        assertFalse(password.isBlank(), "Password cannot be blank.");

        String email = "aboubakr@gmail.com";

        assertFalse(
            adminRepository.existsByEmail(email),
            "An admin with this email already exists."
        );

        Admin admin = new Admin();
        admin.setAdminName("Aboubakr Admin");
        admin.setEmail(email);
        admin.setPasswordHash(passwordEncoder.encode(password));

        for (Permission permission : Permission.values()) {
            AdminPermission adminPermission = new AdminPermission();
            adminPermission.setAdmin(admin);
            adminPermission.setPermissionName(permission);
            admin.getPermissions().add(adminPermission);
        }

        Admin saved = adminRepository.save(admin);

        assertNotNull(saved.getId());
        assertTrue(passwordEncoder.matches(password, saved.getPasswordHash()));
        assertEquals(Permission.values().length, saved.getPermissions().size());

        System.out.println("New admin account created successfully.");
    }
}
