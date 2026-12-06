
package com.fien.backend.email;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public class ResendOtpRequest {

    @NotBlank(message = "Verification token is required")
    @Size(max = 200)
    private String verificationToken;

    public String getVerificationToken() {
        return verificationToken;
    }

    public void setVerificationToken(String verificationToken) {
        this.verificationToken = verificationToken;
    }
}
