package com.vistara.ads.auth;

import com.vistara.ads.common.ApiResponse;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/auth")
@Tag(name = "Authentication", description = "User registration, login, and profile")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    @Operation(summary = "Register a new publisher, advertiser or administrator")
    public ResponseEntity<ApiResponse<AuthDTOs.AuthResponse>> register(@Valid @RequestBody AuthDTOs.RegisterRequest req) {
        AuthDTOs.AuthResponse res = authService.register(req);
        return ResponseEntity.ok(ApiResponse.ok("Registration successful", res));
    }

    @PostMapping("/login")
    @Operation(summary = "Login with email and password")
    public ResponseEntity<ApiResponse<AuthDTOs.AuthResponse>> login(@Valid @RequestBody AuthDTOs.LoginRequest req) {
        AuthDTOs.AuthResponse res = authService.login(req);
        return ResponseEntity.ok(ApiResponse.ok("Login successful", res));
    }

    @GetMapping("/me")
    @Operation(summary = "Get current authenticated user profile")
    public ResponseEntity<ApiResponse<User>> getCurrentUser(Authentication authentication) {
        if (authentication == null) {
            return ResponseEntity.status(401).body(ApiResponse.error("Unauthorized"));
        }
        String userId = (String) authentication.getPrincipal();
        User user = authService.getUserById(userId);
        return ResponseEntity.ok(ApiResponse.ok(user));
    }

    @PostMapping("/forgot-password")
    @Operation(summary = "Initiate password reset via email")
    public ResponseEntity<ApiResponse<String>> forgotPassword(@Valid @RequestBody AuthDTOs.ForgotPasswordRequest req) {
        String token = authService.forgotPassword(req.getEmail());
        return ResponseEntity.ok(ApiResponse.ok("Password reset email sent successfully", token));
    }

    @PostMapping("/reset-password")
    @Operation(summary = "Reset password using reset token")
    public ResponseEntity<ApiResponse<String>> resetPassword(@Valid @RequestBody AuthDTOs.ResetPasswordRequest req) {
        authService.resetPassword(req.getToken(), req.getNewPassword());
        return ResponseEntity.ok(ApiResponse.ok("Password has been reset successfully"));
    }

    @GetMapping("/login-activity")
    @Operation(summary = "Get recent login activity and device history for current user")
    public ResponseEntity<ApiResponse<java.util.List<UserLoginActivity>>> getLoginActivity(Authentication authentication) {
        if (authentication == null) {
            return ResponseEntity.status(401).body(ApiResponse.error("Unauthorized"));
        }
        String userId = (String) authentication.getPrincipal();
        return ResponseEntity.ok(ApiResponse.ok(authService.getUserLoginActivity(userId)));
    }

    @PostMapping("/2fa")
    @Operation(summary = "Enable or disable two-factor authentication")
    public ResponseEntity<ApiResponse<String>> toggleTwoFactor(
            @RequestBody AuthDTOs.TwoFactorToggleRequest req,
            Authentication authentication) {
        if (authentication == null) {
            return ResponseEntity.status(401).body(ApiResponse.error("Unauthorized"));
        }
        String userId = (String) authentication.getPrincipal();
        authService.updateTwoFactor(userId, req.isEnabled());
        return ResponseEntity.ok(ApiResponse.ok(req.isEnabled() ? "Two-Factor Authentication Enabled" : "Two-Factor Authentication Disabled"));
    }

    @PutMapping("/profile")
    @Operation(summary = "Update current user profile and phone")
    public ResponseEntity<ApiResponse<User>> updateProfile(
            @RequestBody AuthDTOs.UpdateProfileRequest req,
            Authentication authentication) {
        if (authentication == null) {
            return ResponseEntity.status(401).body(ApiResponse.error("Unauthorized"));
        }
        String userId = (String) authentication.getPrincipal();
        User updated = authService.updateProfile(userId, req.getFullName(), req.getMobileNumber());
        return ResponseEntity.ok(ApiResponse.ok("Profile updated successfully", updated));
    }
}
