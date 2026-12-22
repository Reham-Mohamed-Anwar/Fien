package com.fien.backend.location;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface GovernorateRepository
        extends JpaRepository<Governorate, Long> {

    Optional<Governorate> findByNameEnIgnoreCase(String nameEn);

    Optional<Governorate> findByNameAr(String nameAr);
}
