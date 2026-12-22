package com.fien.backend.admin;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record AdminPostResponse(
        Long postId,
        String type,
        String title,
        String description,
        LocalDate postDate,
        String status,
        String imageReference,
        LocalDateTime createdAt,
        LocalDateTime updatedAt,

        Long ownerId,
        String ownerName,
        String ownerEmail,

        Long categoryId,
        String categoryName,
        boolean sensitive,

        Long locationId,
        String governorate,
        String city,
        String street
) {
}