package com.quickserve.domain.port;

import com.quickserve.domain.entity.Payment;

import java.util.Optional;

public interface PaymentRepositoryPort {

    Payment save(Payment payment);

    Optional<Payment> findByPaymentId(String paymentId);

    Optional<Payment> findByOrderId(String orderId);

    Optional<Payment> findByRazorpayOrderId(
            String razorpayOrderId
    );
}