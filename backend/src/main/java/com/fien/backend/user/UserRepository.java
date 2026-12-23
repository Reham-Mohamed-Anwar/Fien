package com.fien.backend.user;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import jakarta.persistence.LockModeType;
import java.util.List;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import java.util.Optional;

public interface UserRepository extends
        JpaRepository<NormalUser, Long>,
        JpaSpecificationExecutor<NormalUser> {

    Optional<NormalUser> findByEmail(String email);

    boolean existsByEmail(String email);

    List<NormalUser> findAllByPhoneNum(String phoneNum);

    boolean existsByPhoneNum(String phoneNum);

    /**
     * The signed-in user. Sessions are named after the user ID, because an
     * account can have an email, a phone number, or both.
     */
    default Optional<NormalUser> findByPrincipal(String name) {
        return name != null && name.matches("\\d{1,18}")
                ? findById(Long.valueOf(name))
                : Optional.empty();
    }

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT u FROM NormalUser u WHERE u.userId IN :userIds ORDER BY u.userId")
    List<NormalUser> lockUsersByIds(@Param("userIds") List<Long> userIds);
}