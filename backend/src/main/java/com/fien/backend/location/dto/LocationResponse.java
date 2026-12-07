package com.fien.backend.location.dto;

import java.math.BigDecimal;

public record LocationResponse(
    Long id,
    Long administrativeUnitId,
    String governorate,
    String city,
    String street,
    String buildingNumber,
    String landmark,
    BigDecimal latitude,
    BigDecimal longitude,
    String fullPathAr,
    String fullPathEn
) {
}