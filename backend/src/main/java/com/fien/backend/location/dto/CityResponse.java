package com.fien.backend.location.dto;

import com.fien.backend.location.AdministrativeUnitType;

public record CityResponse(
    Long id,
    String nameAr,
    String nameEn,
    Long governorateId,
    AdministrativeUnitType unitType
) {
}