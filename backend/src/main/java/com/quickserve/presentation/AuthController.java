package com.quickserve.presentation;

import com.quickserve.application.dto.*;
import com.quickserve.application.usecase.RefreshTokenUseCase;
import com.quickserve.application.usecase.RequestOtpUseCase;
import com.quickserve.application.usecase.VerifyOtpUseCase;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/**
 * REST controller for the authentication flow.
 *
 * Delegates entirely to use-cases — no business logic here.
 *
 * Public endpoints (no Bearer token required):
 *   POST /auth/request-otp
 *   POST /auth/verify-otp
 *   POST /auth/refresh
 */
@RestController
@RequestMapping("/api/v1")
public class AuthController {

    private final RequestOtpUseCase  requestOtpUseCase;
    private final VerifyOtpUseCase   verifyOtpUseCase;
    private final RefreshTokenUseCase refreshTokenUseCase;

    public AuthController(RequestOtpUseCase requestOtpUseCase,
                          VerifyOtpUseCase verifyOtpUseCase,
                          RefreshTokenUseCase refreshTokenUseCase) {
        this.requestOtpUseCase   = requestOtpUseCase;
        this.verifyOtpUseCase    = verifyOtpUseCase;
        this.refreshTokenUseCase = refreshTokenUseCase;
    }

    /**
     * Step 1 of auth: request an OTP for a mobile number.
     * Creates a new user record if the number is not yet registered.
     */
    @PostMapping("/auth/request-otp")
    public ResponseEntity<RequestOtpResponse> requestOtp(
            @RequestBody RequestOtpRequest request) {
        return ResponseEntity.ok(requestOtpUseCase.execute(request));
    }

    /**
     * Step 2 of auth: submit the OTP to receive JWT tokens.
     * Returns an access + refresh token pair on success.
     */
    @PostMapping("/auth/verify-otp")
    public ResponseEntity<VerifyOtpResponse> verifyOtp(
            @RequestBody VerifyOtpRequest request) {
        return ResponseEntity.ok(verifyOtpUseCase.execute(request));
    }

    /**
     * Exchanges a valid refresh token for a fresh access + refresh token pair
     * (token rotation).
     */
    @PostMapping("/auth/refresh")
    public ResponseEntity<RefreshTokenResponse> refresh(
            @RequestBody RefreshTokenRequest request) {
        return ResponseEntity.ok(refreshTokenUseCase.execute(request));
    }
}