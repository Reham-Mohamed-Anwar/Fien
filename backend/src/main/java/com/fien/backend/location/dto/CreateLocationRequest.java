package com.fien.backend.location.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;

public record CreateLocationRequest(

    @NotNull
    Long administrativeUnitId,

    @Size(max = 250)
    String street,

    @Size(max = 50)
    String buildingNumber,

    @Size(max = 250)
    String landmark,

    BigDecimal latitude,

    BigDecimal longitude

) {
}