package com.fien.backend.location.dto;

import com.fien.backend.location.AdministrativeUnitType;
import java.math.BigDecimal;

public record AdministrativeUnitResponse(
    Long id,
    String nameAr,
    String nameEn,
    AdministrativeUnitType unitType,
    Long parentId,
    BigDecimal latitude,
    BigDecimal longitude
) {
}