
package com.fien.backend.user;

public class RegisterResponse {

    private Long userId;
    private String message;
    private String verificationToken;

    public RegisterResponse(
            Long userId,
            String message,
            String verificationToken) {

        this.userId = userId;
        this.message = message;
        this.verificationToken = verificationToken;
    }

    public Long getUserId() {
        return userId;
    }

    public String getMessage() {
        return message;
    }

    public String getVerificationToken() {
        return verificationToken;
    }
}
