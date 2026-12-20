
package com.fien.backend.user;

import java.time.LocalDate;
import java.time.Period;
import java.util.Locale;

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

        String email = request.getEmail()
                .trim()
                .toLowerCase(Locale.ROOT);

        if (userRepository.existsByEmail(email)) {
            throw new IllegalArgumentException(
                    "Email is already registered");
        }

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

        user.setPhoneNum(request.getPhoneNum());
        user.setGovernorate(request.getGovernorate());
        user.setDateOfBirth(dateOfBirth);

        // Account is active without email verification for now
        user.setEmailVerified(true);
        user.setAccountStatus("ACTIVE");

        NormalUser savedUser = userRepository.save(user);

        return new RegisterResponse(
                savedUser.getUserId(),
                "User registered successfully."
        );
    }

    // Login User
    public Authentication login(LoginRequest request) {

        String email = request.getEmail()
                .trim()
                .toLowerCase(Locale.ROOT);

        return authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        email,
                        request.getPassword()
                )
        );
    }

    // Get Current User Profile
    @Transactional(readOnly = true)
    public UserProfileResponse getCurrentUserProfile(String email) {

        NormalUser user = userRepository.findByEmail(email)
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
            String email,
            UpdateProfileRequest request) {

        NormalUser user = userRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalArgumentException(
                        "User not found"
                ));

        user.setUserName(request.getUserName().trim());
        user.setPhoneNum(request.getPhoneNum());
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

