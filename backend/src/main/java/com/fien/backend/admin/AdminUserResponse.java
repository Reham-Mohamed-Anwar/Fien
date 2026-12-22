package com.fien.backend.admin;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record AdminUserResponse(
        Long userId,
        String userName,
        String email,
        String phoneNum,
        LocalDate dateOfBirth,
        String governorate,
        String profileImage,
        boolean emailVerified,
        String accountStatus,
        LocalDateTime createdAt
) {
}
