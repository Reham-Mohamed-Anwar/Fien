
package com.fien.backend.user;

import java.time.LocalDate;
import java.time.LocalDateTime;

public class UserProfileResponse {

    private Long userId;
    private String userName;
    private String email;
    private String phoneNum;
    private LocalDate dateOfBirth;
    private String governorate;
    private String profileImage;
    private LocalDateTime createdAt;

    public UserProfileResponse(
            Long userId,
            String userName,
            String email,
            String phoneNum,
            LocalDate dateOfBirth,
            String governorate,
            String profileImage,
            LocalDateTime createdAt) {

        this.userId = userId;
        this.userName = userName;
        this.email = email;
        this.phoneNum = phoneNum;
        this.dateOfBirth = dateOfBirth;
        this.governorate = governorate;
        this.profileImage = profileImage;
        this.createdAt = createdAt;
    }

    public Long getUserId() {
        return userId;
    }

    public String getUserName() {
        return userName;
    }

    public String getEmail() {
        return email;
    }

    public String getPhoneNum() {
        return phoneNum;
    }

    public LocalDate getDateOfBirth() {
        return dateOfBirth;
    }

    public String getGovernorate() {
        return governorate;
    }

    public String getProfileImage() {
        return profileImage;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }
}
