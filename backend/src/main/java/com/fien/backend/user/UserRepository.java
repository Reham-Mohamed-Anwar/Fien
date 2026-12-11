package com.fien.backend.user;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import java.util.Optional;

public interface UserRepository extends
        JpaRepository<NormalUser, Long>,
        JpaSpecificationExecutor<NormalUser> {

    Optional<NormalUser> findByEmail(String email);

    boolean existsByEmail(String email);
}