
package com.fien.backend.admin;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Locale;

@Component
public class AdminBootstrap implements CommandLineRunner {

    private final AdminRepository adminRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.admin.bootstrap.enabled:false}")
    private boolean bootstrapEnabled;

    @Value("${app.admin.bootstrap.name:}")
    private String adminName;

    @Value("${app.admin.bootstrap.email:}")
    private String adminEmail;

    @Value("${app.admin.bootstrap.password:}")
    private String adminPassword;

    public AdminBootstrap(
            AdminRepository adminRepository,
            PasswordEncoder passwordEncoder) {
        this.adminRepository = adminRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    @Transactional
    public void run(String... args) {

        if (!bootstrapEnabled) {
            return;
        }

        if (adminEmail.isBlank()
                || adminName.isBlank()
                || adminPassword.isBlank()) {
            throw new IllegalStateException(
                    "Admin bootstrap credentials are required"
            );
        }

        String normalizedEmail =
                adminEmail.trim().toLowerCase(Locale.ROOT);

        if (adminRepository.count() > 0) {
            throw new IllegalStateException(
                    "Admin bootstrap is enabled but an admin already exists. Disable bootstrap."
            );
        }

        Admin admin = new Admin();
        admin.setAdminName(adminName.trim());
        admin.setEmail(normalizedEmail);
        admin.setPasswordHash(passwordEncoder.encode(adminPassword));

        for (Permission permission : Permission.values()) {
            AdminPermission adminPermission = new AdminPermission();
            adminPermission.setAdmin(admin);
            adminPermission.setPermissionName(permission);
            admin.getPermissions().add(adminPermission);
        }

        adminRepository.save(admin);

        System.out.println("Initial admin account created successfully.");
    }
}


