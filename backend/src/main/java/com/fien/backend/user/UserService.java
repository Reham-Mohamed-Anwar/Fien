
package com.fien.backend.user;

import java.time.LocalDate;
import java.time.Period;
import java.util.Locale;

import com.fien.backend.email.OtpService;

import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final AuthenticationManager authenticationManager;
    private final OtpService otpService;

    public UserService(
            UserRepository userRepository,
            PasswordEncoder passwordEncoder,
            AuthenticationManager authenticationManager,
            OtpService otpService) {

        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.authenticationManager = authenticationManager;
        this.otpService = otpService;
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

        // New accounts remain pending until verification is complete
        user.setEmailVerified(false);
        user.setAccountStatus("PENDING");

        NormalUser savedUser = userRepository.save(user);

        // Start email verification and send OTP
        String verificationToken =
                otpService.startVerification(savedUser);

        return new RegisterResponse(
                savedUser.getUserId(),
                "User registered successfully. Verification code sent to your email.",
                verificationToken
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
                user.getUserName(),
                user.getEmail(),
                user.getPhoneNum(),
                user.getDateOfBirth(),
                user.getGovernorate(),
                user.getProfileImage(),
                user.getCreatedAt()
        );
    }
}
