
package com.fien.backend.email;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface EmailVerificationRepository
        extends JpaRepository<EmailVerification, Long> {

    Optional<EmailVerification> findByUserUserId(Long userId);

    Optional<EmailVerification> findByVerificationTokenHash(
            String verificationTokenHash
    );
}
