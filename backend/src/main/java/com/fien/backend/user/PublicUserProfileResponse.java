
package com.fien.backend.user;

import java.time.LocalDateTime;

public class PublicUserProfileResponse {

    private Long userId;
    private String userName;
    private String profileImage;
    private String governorate;
    private LocalDateTime createdAt;

    public PublicUserProfileResponse(
            Long userId,
            String userName,
            String profileImage,
            String governorate,
            LocalDateTime createdAt) {

        this.userId = userId;
        this.userName = userName;
        this.profileImage = profileImage;
        this.governorate = governorate;
        this.createdAt = createdAt;
    }

    public Long getUserId() {
        return userId;
    }

    public String getUserName() {
        return userName;
    }

    public String getProfileImage() {
        return profileImage;
    }

    public String getGovernorate() {
        return governorate;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
}
