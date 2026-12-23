
package com.fien.backend.user;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.validation.Valid;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.web.context.SecurityContextRepository;
import org.springframework.security.web.csrf.CsrfToken;
import org.springframework.web.bind.annotation.*;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/auth")
public class UserController {

    private final UserService userService;
    private final SecurityContextRepository securityContextRepository;

    public UserController(
            UserService userService,
            SecurityContextRepository securityContextRepository) {

        this.userService = userService;
        this.securityContextRepository = securityContextRepository;
    }

    // Get CSRF Token
    @GetMapping("/csrf")
    public ResponseEntity<?> getCsrfToken(CsrfToken csrfToken) {

        return ResponseEntity.ok(
                Map.of(
                        "token", csrfToken.getToken(),
                        "headerName", csrfToken.getHeaderName()
                )
        );
    }

    // Register User
    @PostMapping("/register")
    public ResponseEntity<RegisterResponse> register(
            @Valid @RequestBody RegisterRequest request) {

        RegisterResponse response = userService.register(request);

        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(response);
    }

    // Login User
    @PostMapping("/login")
    public ResponseEntity<?> login(
            @Valid @RequestBody LoginRequest request,
            HttpServletRequest httpRequest,
            HttpServletResponse httpResponse) {

        Authentication authentication = userService.login(request);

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
                sessionInfo("Login successful", authentication));
    }

    // Get Current Logged-in User
    @GetMapping("/me")
    public ResponseEntity<?> getCurrentUser(Authentication authentication) {

        return ResponseEntity.ok(
                sessionInfo("Session is active", authentication));
    }

    // The email is null for accounts that only have a phone number.
    private Map<String, Object> sessionInfo(
            String message,
            Authentication authentication) {

        Map<String, Object> info = new LinkedHashMap<>();
        info.put("message", message);
        info.put("email", userService.getSessionEmail(
                authentication.getName()));
        return info;
    }

    // Logout User
    @PostMapping("/logout")
    public ResponseEntity<?> logout(
            HttpServletRequest request,
            HttpServletResponse response) {

        new org.springframework.security.web.authentication.logout
                .SecurityContextLogoutHandler().logout(
                        request,
                        response,
                        SecurityContextHolder.getContext().getAuthentication()
                );

        return ResponseEntity.ok(
                Map.of("message", "Logout successful")
        );
    }

    // Get Current User Profile
    @GetMapping("/profile")
    public ResponseEntity<UserProfileResponse> getCurrentUserProfile(
            Authentication authentication) {

        UserProfileResponse profile =
                userService.getCurrentUserProfile(authentication.getName());

        return ResponseEntity.ok(profile);
    }

    // Update Current User Profile
    @PutMapping("/profile")
    public ResponseEntity<UserProfileResponse> updateCurrentUserProfile(
            @Valid @RequestBody UpdateProfileRequest request,
            Authentication authentication) {

        UserProfileResponse updatedProfile =
                userService.updateCurrentUserProfile(
                        authentication.getName(),
                        request
                );

        return ResponseEntity.ok(updatedProfile);
    }
}
