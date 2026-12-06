
package com.fien.backend.email;

import com.fien.backend.user.NormalUser;
import com.fien.backend.user.UserRepository;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Base64;
import java.util.Locale;

@Service
public class OtpService {

    private static final int OTP_EXPIRY_MINUTES = 5;
    private static final int TOKEN_EXPIRY_MINUTES = 60;
    private static final int RESEND_COOLDOWN_SECONDS = 60;
    private static final int MAX_ATTEMPTS = 5;

    private static final SecureRandom RANDOM = new SecureRandom();

    private final EmailVerificationRepository verificationRepository;
    private final UserRepository userRepository;
    private final EmailService emailService;
    private final byte[] otpSecret;

    public OtpService(
            EmailVerificationRepository verificationRepository,
            UserRepository userRepository,
            EmailService emailService,
            @Value("${app.otp.secret}") String otpSecret) {

        this.verificationRepository = verificationRepository;
        this.userRepository = userRepository;
        this.emailService = emailService;

        this.otpSecret = Base64.getDecoder().decode(otpSecret);

        if (this.otpSecret.length < 32) {
            throw new IllegalArgumentException(
                    "OTP secret must contain at least 32 bytes");
        }
    }

        // Start email verification for a newly registered user
    @Transactional
    public String startVerification(NormalUser user) {

        if (user.isEmailVerified()) {
            throw new IllegalStateException(
                    "Email is already verified");
        }

        EmailVerification verification =
                verificationRepository
                        .findByUserUserId(user.getUserId())
                        .orElseGet(EmailVerification::new);

        if (verification.isVerified()) {
            throw new IllegalStateException(
                    "Email is already verified");
        }

        String token = generateVerificationToken();

        LocalDateTime now = LocalDateTime.now();

        verification.setUser(user);
        verification.setVerificationTokenHash(hashToken(token));
        verification.setVerificationTokenExpiresAt(
                now.plusMinutes(TOKEN_EXPIRY_MINUTES));

        // Generate OTP, populate required fields, and save once.
        sendNewOtp(user, verification);

        return token;
    }

    // Resend OTP using a valid verification token
    @Transactional
    public void resendOtp(String submittedToken) {

        EmailVerification verification =
                findValidVerification(submittedToken);

        NormalUser user = verification.getUser();

        if (user.isEmailVerified() || verification.isVerified()) {
            throw new IllegalStateException(
                    "Email is already verified");
        }

        sendNewOtp(user, verification);
    }

    // Verify OTP using email and verification token
    @Transactional
    public boolean verifyOtp(
            String email,
            String submittedToken,
            String submittedOtp) {

        String normalizedEmail = normalizeEmail(email);

        EmailVerification verification =
                findValidVerification(submittedToken);

        NormalUser user = verification.getUser();

        if (!user.getEmail().equals(normalizedEmail)) {
            return false;
        }

        if (user.isEmailVerified() || verification.isVerified()) {
            return false;
        }

        LocalDateTime now = LocalDateTime.now();

        if (verification.getExpiresAt() == null
                || !now.isBefore(verification.getExpiresAt())) {
            return false;
        }

        if (verification.getAttempts() >= MAX_ATTEMPTS) {
            return false;
        }

        // Count every submitted attempt
        verification.setAttempts(
                verification.getAttempts() + 1);

        String storedOtpHash = verification.getOtpHash();

        if (storedOtpHash == null || submittedOtp == null) {
            verificationRepository.save(verification);
            return false;
        }

        String submittedHash = hashOtp(submittedOtp);

        boolean matches = MessageDigest.isEqual(
                storedOtpHash.getBytes(StandardCharsets.UTF_8),
                submittedHash.getBytes(StandardCharsets.UTF_8)
        );

        if (!matches) {
            verificationRepository.save(verification);
            return false;
        }

        verification.setVerified(true);
        user.setEmailVerified(true);

        userRepository.save(user);
        verificationRepository.save(verification);

        return true;
    }

    // Resume verification after token expiration or maximum failed attempts
    @Transactional
    public void resumeVerification(String email) {

        String normalizedEmail = normalizeEmail(email);

        // Always return the same result for unknown emails
        NormalUser user = userRepository.findByEmail(normalizedEmail)
                .orElse(null);

        if (user == null) {
            return;
        }

        if (user.isEmailVerified()
                || !"PENDING".equals(user.getAccountStatus())) {
            return;
        }

        EmailVerification verification =
                verificationRepository
                        .findByUserUserId(user.getUserId())
                        .orElse(null);

        if (verification == null) {
            return;
        }

        if (verification.isVerified()) {
            return;
        }

        LocalDateTime now = LocalDateTime.now();

        LocalDateTime tokenExpiry =
                verification.getVerificationTokenExpiresAt();

        boolean tokenExpired = tokenExpiry == null
                || !now.isBefore(tokenExpiry);

        boolean attemptsExhausted =
                verification.getAttempts() >= MAX_ATTEMPTS;

        // Do not replace a still-valid verification session unnecessarily
        if (!tokenExpired && !attemptsExhausted) {
            return;
        }

        // Check resend cooldown before creating a new session
        if (verification.getLastSentAt() != null
                && now.isBefore(
                        verification.getLastSentAt()
                                .plusSeconds(RESEND_COOLDOWN_SECONDS))) {
            return;
        }

        String newToken = generateVerificationToken();

        verification.setVerificationTokenHash(
                hashToken(newToken));

        verification.setVerificationTokenExpiresAt(
                now.plusMinutes(TOKEN_EXPIRY_MINUTES));

        // A new verification session starts with a fresh attempt limit
        verification.setAttempts(0);

        verificationRepository.save(verification);

        // Send both the new OTP and the new token to the registered email
        sendNewOtp(user, verification, newToken);
    }

    // Find verification record using its token
    private EmailVerification findValidVerification(
            String submittedToken) {

        if (submittedToken == null || submittedToken.isBlank()) {
            throw new IllegalArgumentException(
                    "Verification token is required");
        }

        String tokenHash = hashToken(submittedToken);

        EmailVerification verification =
                verificationRepository
                        .findByVerificationTokenHash(tokenHash)
                        .orElseThrow(() -> new IllegalArgumentException(
                                "Invalid verification token"));

        LocalDateTime expiresAt =
                verification.getVerificationTokenExpiresAt();

        if (expiresAt == null
                || !LocalDateTime.now().isBefore(expiresAt)) {
            throw new IllegalArgumentException(
                    "Verification token has expired");
        }

        return verification;
    }

    // Generate and send a new OTP
    private void sendNewOtp(
            NormalUser user,
            EmailVerification verification) {

        sendNewOtp(user, verification, null);
    }

    // Generate and send OTP, optionally including a new token
    private void sendNewOtp(
            NormalUser user,
            EmailVerification verification,
            String tokenForEmail) {

        LocalDateTime now = LocalDateTime.now();

        if (verification.getLastSentAt() != null
                && now.isBefore(
                        verification.getLastSentAt()
                                .plusSeconds(RESEND_COOLDOWN_SECONDS))) {

            throw new IllegalStateException(
                    "Please wait before requesting another OTP");
        }

        if (verification.getAttempts() >= MAX_ATTEMPTS) {
            throw new IllegalStateException(
                    "Maximum verification attempts reached. Please resume verification.");
        }

        String otp = generateOtp();

        verification.setOtpHash(hashOtp(otp));
        verification.setExpiresAt(
                now.plusMinutes(OTP_EXPIRY_MINUTES));

        // Do not reset attempts when resending an OTP
        verification.setLastSentAt(now);
        verification.setVerified(false);

        verificationRepository.save(verification);

        String emailBody =
                "Your F!en verification code is: " + otp
                        + "\n\nThis code expires in 5 minutes."
                        + "\nDo not share this code with anyone.";

        if (tokenForEmail != null) {
            emailBody +=
                    "\n\nYour new verification token is:\n"
                            + tokenForEmail
                            + "\n\nThis token expires in 60 minutes."
                            + "\nUse this token with your OTP in the F!en app.";
        }

        emailService.sendEmail(
                user.getEmail(),
                "F!en Email Verification",
                emailBody
        );
    }

    // Generate a six-digit OTP
    private String generateOtp() {

        int number = RANDOM.nextInt(1_000_000);

        return String.format("%06d", number);
    }

    // Generate a cryptographically secure verification token
    private String generateVerificationToken() {

        byte[] tokenBytes = new byte[32];

        RANDOM.nextBytes(tokenBytes);

        return Base64.getUrlEncoder()
                .withoutPadding()
                .encodeToString(tokenBytes);
    }

    // Hash OTP using HMAC-SHA256
    private String hashOtp(String otp) {

        try {
            Mac mac = Mac.getInstance("HmacSHA256");

            SecretKeySpec key = new SecretKeySpec(
                    otpSecret,
                    "HmacSHA256"
            );

            mac.init(key);

            byte[] hash = mac.doFinal(
                    otp.getBytes(StandardCharsets.UTF_8)
            );

            return Base64.getEncoder().encodeToString(hash);

        } catch (Exception exception) {
            throw new IllegalStateException(
                    "Could not hash OTP", exception);
        }
    }

    // Hash verification token using SHA-256
    private String hashToken(String token) {

        try {
            MessageDigest digest =
                    MessageDigest.getInstance("SHA-256");

            byte[] hash = digest.digest(
                    token.getBytes(StandardCharsets.UTF_8)
            );

            return Base64.getEncoder().encodeToString(hash);

        } catch (Exception exception) {
            throw new IllegalStateException(
                    "Could not hash verification token", exception);
        }
    }

    // Normalize email
    private String normalizeEmail(String email) {

        if (email == null || email.isBlank()) {
            throw new IllegalArgumentException(
                    "Email is required");
        }

        return email.trim().toLowerCase(Locale.ROOT);
    }
}
