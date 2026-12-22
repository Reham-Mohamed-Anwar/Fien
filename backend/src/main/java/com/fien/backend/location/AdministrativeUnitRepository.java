
package com.fien.backend.location;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface AdministrativeUnitRepository
        extends JpaRepository<AdministrativeUnit, Long> {

    List<AdministrativeUnit> findByUnitTypeAndActiveTrueOrderByNameArAsc(
        AdministrativeUnitType unitType
    );

    List<AdministrativeUnit> findByParent_IdAndActiveTrueOrderByNameArAsc(
        Long parentId
    );

    List<AdministrativeUnit> findByParent_IdAndUnitTypeAndActiveTrueOrderByNameArAsc(
        Long parentId,
        AdministrativeUnitType unitType
    );

    List<AdministrativeUnit> findByNameArContainingIgnoreCaseAndActiveTrue(
        String name
    );

    List<AdministrativeUnit> findByNameEnContainingIgnoreCaseAndActiveTrue(
        String name
    );
}
