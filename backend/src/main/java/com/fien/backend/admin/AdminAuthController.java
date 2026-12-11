
package com.fien.backend.admin;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;

import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.web.bind.annotation.*;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;

import java.util.Map;

@RestController
@RequestMapping("/api/admin/auth")
public class AdminAuthController {

    private final AuthenticationManager adminAuthenticationManager;
    private final SecurityContextRepository securityContextRepository;

    public AdminAuthController(
            AuthenticationManager adminAuthenticationManager,
            SecurityContextRepository securityContextRepository) {

        this.adminAuthenticationManager = adminAuthenticationManager;
        this.securityContextRepository = securityContextRepository;
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(
            @Valid @RequestBody AdminLoginRequest request,
            HttpServletRequest httpRequest,
            HttpServletResponse httpResponse) {

        Authentication authentication =
                adminAuthenticationManager.authenticate(
                        new UsernamePasswordAuthenticationToken(
                                request.getEmail().trim().toLowerCase(),
                                request.getPassword()
                        )
                );

        SecurityContext context =
                SecurityContextHolder.createEmptyContext();

        context.setAuthentication(authentication);

        SecurityContextHolder.setContext(context);

        securityContextRepository.saveContext(
                context,
                httpRequest,
                httpResponse
        );

        return ResponseEntity.ok(
                Map.of(
                        "message", "Admin login successful",
                        "email", authentication.getName()
                )
        );
    }

    @GetMapping("/me")
    public ResponseEntity<?> getCurrentAdmin(
            Authentication authentication) {

        return ResponseEntity.ok(
                Map.of(
                        "message", "Admin session is active",
                        "email", authentication.getName(),
                        "authorities", authentication.getAuthorities()
                )
        );
    }
@PostMapping("/logout")
public ResponseEntity<?> logout(
        HttpServletRequest request,
        HttpServletResponse response,
        Authentication authentication) {

    new SecurityContextLogoutHandler().logout(
            request,
            response,
            authentication
    );

    return ResponseEntity.ok(
            Map.of("message", "Admin logout successful")
    );
}
}
