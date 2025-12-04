package com.app.chat.dto;

import lombok.Data;
import jakarta.validation.constraints.NotBlank;
import java.util.Set;

public class AuthDto {
    @Data
    public static class LoginRequest {
        @NotBlank
        private String username;
        @NotBlank
        private String password;
    }

    @Data
    public static class SignupRequest {
        @NotBlank
        private String username;
        @NotBlank
        private String email;
        private Set<String> roles;
        @NotBlank
        private String password;
    }

    @Data
    public static class TokenRefreshRequest {
        @NotBlank
        private String refreshToken;
    }

    @Data
    public static class JwtResponse {
        private String token;
        private String type = "Bearer";
        private String refreshToken;
        private String id;
        private String username;
        private String email;
        private Set<String> roles;

        public JwtResponse(String accessToken, String refreshToken, String id, String username, String email,
                Set<String> roles) {
            this.token = accessToken;
            this.refreshToken = refreshToken;
            this.id = id;
            this.username = username;
            this.email = email;
            this.roles = roles;
        }
    }

    @Data
    public static class TokenRefreshResponse {
        private String accessToken;
        private String refreshToken;
        private String tokenType = "Bearer";

        public TokenRefreshResponse(String accessToken, String refreshToken) {
            this.accessToken = accessToken;
            this.refreshToken = refreshToken;
        }
    }
}
