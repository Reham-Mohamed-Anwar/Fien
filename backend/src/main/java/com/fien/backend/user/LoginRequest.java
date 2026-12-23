package com.fien.backend.user;

import com.fasterxml.jackson.annotation.JsonAlias;

import jakarta.validation.constraints.NotBlank;

public class LoginRequest {

    // An email or a phone number. Older app versions send it as "email".
    @NotBlank(message = "Email or phone number is required")
    @JsonAlias("email")
    private String login;

    @NotBlank(message = "Password is required")
    private String password;

    public LoginRequest() {
    }

    public String getLogin() {
        return login;
    }

    public void setLogin(String login) {
        this.login = login;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }
}
