package com.fien.backend.location.dto;

import com.fien.backend.location.AdministrativeUnitType;

public record AdministrativeUnitSearchResponse(
    Long id,
    String nameAr,
    String nameEn,
    AdministrativeUnitType unitType,
    String fullPathAr,
    String fullPathEn
) {
}