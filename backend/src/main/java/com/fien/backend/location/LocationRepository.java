package com.fien.backend.location;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface LocationRepository extends JpaRepository<Location, Long> {

    List<Location> findByAdministrativeUnit_Id(Long administrativeUnitId);

    List<Location> findByAdministrativeUnit_IdAndStreetContainingIgnoreCase(
        Long administrativeUnitId,
        String street
    );
}