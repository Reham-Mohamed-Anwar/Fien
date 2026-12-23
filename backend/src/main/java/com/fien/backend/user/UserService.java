
package com.fien.backend.user;

import java.time.LocalDate;
import java.time.Period;
import java.util.Locale;
import java.util.Objects;

import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;

    public UserService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            @Qualifier("authenticationManager") AuthenticationManager authenticationManager) {

        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
    }

    // Register User
    @Transactional
    public RegisterResponse register(RegisterRequest request) {

        String email = normalizeEmail(request.getEmail());
        String phoneNum = PhoneNumbers.requireValid(request.getPhoneNum());

        if (email == null && phoneNum == null) {
            throw new IllegalArgumentException(
                    "An email or a phone number is required");
        }

        if (email != null && userRepository.existsByEmail(email)) {
            throw new IllegalArgumentException(
                    "Email is already registered");
        }

        requireUnusedPhone(phoneNum);

        // Parse and validate date of birth
        LocalDate dateOfBirth =
                LocalDate.parse(request.getDateOfBirth());

        if (dateOfBirth.isAfter(LocalDate.now())) {
            throw new IllegalArgumentException(
                    "Date of birth cannot be in the future");
        }

        // Check minimum age (16 years)
        int age = Period.between(
                dateOfBirth,
                LocalDate.now()
        ).getYears();

        if (age < 16) {
            throw new IllegalArgumentException(
                    "You must be at least 16 years old to register");
        }

        NormalUser user = new NormalUser();

        user.setUserName(request.getUserName().trim());
        user.setEmail(email);

        String hashedPassword =
                passwordEncoder.encode(request.getPassword());

        user.setPasswordHash(hashedPassword);

        user.setPhoneNum(phoneNum);
        user.setGovernorate(request.getGovernorate());
        user.setDateOfBirth(dateOfBirth);

        // Account is active without email verification for now
        user.setEmailVerified(email != null);
        user.setAccountStatus("ACTIVE");

        NormalUser savedUser = userRepository.save(user);

        return new RegisterResponse(
                savedUser.getUserId(),
                "User registered successfully."
        );
    }

    private String normalizeEmail(String email) {
        return email == null || email.isBlank()
                ? null
                : email.trim().toLowerCase(Locale.ROOT);
    }

    // A phone number is a login, so new accounts cannot share one.
    private void requireUnusedPhone(String phoneNum) {
        if (phoneNum != null && userRepository.existsByPhoneNum(phoneNum)) {
            throw new IllegalArgumentException(
                    "Phone number is already registered");
        }
    }

    // Login User with an email or a phone number
    public Authentication login(LoginRequest request) {

        return authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        request.getLogin().trim(),
                        request.getPassword()
                )
        );
    }

    // Admin sessions are named after the admin's email.
    @Transactional(readOnly = true)
    public String getSessionEmail(String principal) {
        var user = userRepository.findByPrincipal(principal);
        return user.isPresent() ? user.get().getEmail() : principal;
    }

    // Get Current User Profile
    @Transactional(readOnly = true)
    public UserProfileResponse getCurrentUserProfile(String principal) {

        NormalUser user = userRepository.findByPrincipal(principal)
                .orElseThrow(() -> new IllegalArgumentException(
                        "User not found"
                ));

        return new UserProfileResponse(
        user.getUserId(),
        user.getUserName(),
        user.getEmail(),
        user.getPhoneNum(),
        user.getDateOfBirth(),
        user.getGovernorate(),
        user.getProfileImage(),
        user.getCreatedAt()
);
    }

    // Update Current User Profile
    @Transactional
    public UserProfileResponse updateCurrentUserProfile(
            String principal,
            UpdateProfileRequest request) {

        NormalUser user = userRepository.findByPrincipal(principal)
                .orElseThrow(() -> new IllegalArgumentException(
                        "User not found"
                ));

        user.setUserName(request.getUserName().trim());
        updatePhone(user, request.getPhoneNum());
        user.setGovernorate(request.getGovernorate());
        user.setProfileImage(request.getProfileImage());

        if (request.getDateOfBirth() != null
                && !request.getDateOfBirth().isBlank()) {

            user.setDateOfBirth(
                    LocalDate.parse(request.getDateOfBirth())
            );
        } else {
            user.setDateOfBirth(null);
        }

        return new UserProfileResponse(
                user.getUserId(),
                user.getUserName(),
                user.getEmail(),
                user.getPhoneNum(),
                user.getDateOfBirth(),
                user.getGovernorate(),
                user.getProfileImage(),
                user.getCreatedAt()
        );
    }

    private void updatePhone(NormalUser user, String input) {

        String phoneNum = PhoneNumbers.normalize(input);

        // Numbers saved before these rules stay valid while unchanged.
        if (Objects.equals(phoneNum,
                PhoneNumbers.normalize(user.getPhoneNum()))) {
            return;
        }

        if (phoneNum == null && user.getEmail() == null) {
            throw new IllegalArgumentException(
                    "A phone number is required when there is no email");
        }

        PhoneNumbers.requireValid(phoneNum);
        requireUnusedPhone(phoneNum);
        user.setPhoneNum(phoneNum);
    }

    // Get Another User's Public Profile
    @Transactional(readOnly = true)
    public PublicUserProfileResponse getPublicUserProfile(Long userId) {

        NormalUser user = userRepository.findById(userId)
                .orElseThrow(() -> new IllegalArgumentException("User not found"));

        return new PublicUserProfileResponse(
                user.getUserId(),
                user.getUserName(),
                user.getProfileImage(),
                user.getGovernorate(),
                user.getCreatedAt()
        );
    }

}

