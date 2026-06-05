package com.quickserve.application.usecase;

import com.quickserve.application.dto.RequestOtpRequest;
import com.quickserve.application.dto.RequestOtpResponse;
import com.quickserve.application.usecase.RequestOtpUseCase;
import com.quickserve.domain.entity.EndUser;
import com.quickserve.domain.port.EndUserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.security.SecureRandom;
import java.time.LocalDateTime;

@Service
public class RequestOtpUseCaseImpl implements RequestOtpUseCase {

    private static final int OTP_LENGTH         = 6;
    private static final int OTP_EXPIRY_MINUTES = 5;

    private final EndUserRepository endUserRepository;

    public RequestOtpUseCaseImpl(EndUserRepository endUserRepository) {
        this.endUserRepository = endUserRepository;
    }

    @Override
    @Transactional
    public RequestOtpResponse execute(RequestOtpRequest request) {

        // Resolve existing user or create a new one
        EndUser user = endUserRepository
                .findByMobileNumber(request.getMobileNumber())
                .orElseGet(() -> EndUser.createNew(request.getMobileNumber()));

        // Generate OTP and stamp expiry
        String otp = generateOtp();
        user.applyOtp(otp, LocalDateTime.now().plusMinutes(OTP_EXPIRY_MINUTES));
        endUserRepository.save(user);

        // TODO: inject SmsPort and send the OTP via SMS gateway
        // smsPort.send(user.getMobileNumber(), otp);

        // Dev-only: echo OTP in response. Remove before production.
        return new RequestOtpResponse(
                "OTP sent to " + request.getMobileNumber() + " [dev: " + otp + "]"
        );
    }

    private String generateOtp() {
        int value = new SecureRandom().nextInt((int) Math.pow(10, OTP_LENGTH));
        return String.format("%0" + OTP_LENGTH + "d", value);
    }
}