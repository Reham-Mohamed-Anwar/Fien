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

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT u FROM NormalUser u WHERE u.userId IN :userIds ORDER BY u.userId")
    List<NormalUser> lockUsersByIds(@Param("userIds") List<Long> userIds);
}