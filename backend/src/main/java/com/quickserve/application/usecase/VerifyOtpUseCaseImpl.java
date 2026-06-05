package com.quickserve.application.usecase.impl;

import com.quickserve.application.dto.VerifyOtpRequest;
import com.quickserve.application.dto.VerifyOtpResponse;
import com.quickserve.application.usecase.VerifyOtpUseCase;
import com.quickserve.domain.entity.EndUser;
import com.quickserve.domain.port.EndUserRepository;
import com.quickserve.infrastructure.security.service.JwtService;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;

@Service
public class VerifyOtpUseCaseImpl implements VerifyOtpUseCase {

    private final EndUserRepository endUserRepository;
    private final JwtService        jwtService;

    public VerifyOtpUseCaseImpl(EndUserRepository endUserRepository,
                                JwtService jwtService) {
        this.endUserRepository = endUserRepository;
        this.jwtService        = jwtService;
    }

    @Override
    @Transactional
    public VerifyOtpResponse execute(VerifyOtpRequest request) {

        // 1. Find user
        EndUser user = endUserRepository
                .findByMobileNumber(request.getMobileNumber())
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.NOT_FOUND, "Mobile number not registered"));

        // 2. Validate OTP value
        if (user.getOtp() == null || !user.getOtp().equals(request.getOtp())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Invalid OTP");
        }

        // 3. Validate OTP expiry
        if (user.getOtpExpiresAt() == null ||
                LocalDateTime.now().isAfter(user.getOtpExpiresAt())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "OTP has expired");
        }

        // 4. Validate account is active
        if (!user.isActive()) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Account is inactive");
        }

        // 5. Mark verified + update last login
        user.markOtpVerified();
        endUserRepository.save(user);

        // 6. Issue token pair
        String accessToken  = jwtService.generateAccessToken(user.getId());
        String refreshToken = jwtService.generateRefreshToken(user.getId());

        return new VerifyOtpResponse(accessToken, refreshToken, user.getId().toString());
    }
}