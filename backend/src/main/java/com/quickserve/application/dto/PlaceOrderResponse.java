package com.quickserve.application.dto;

import com.fasterxml.jackson.annotation.JsonFormat;

import java.time.LocalDateTime;

/**
 * Response returned by POST /api/v1/orders/place.
 *
 * Intentionally slim — dispatch is handled entirely by AWS Lambda.
 * The customer app polls Firestore for real-time dispatch updates
 * (partner list, assignment, etc.) after receiving this response.
 */
public class PlaceOrderResponse {

    private final String orderId;

    /**
     * Always "DISPATCHING" on a successful place-order call.
     * The SQS message has been published; Lambda will take it from here.
     */
    private final String status;

    private final int finalAmount;

    @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm:ss")
    private final LocalDateTime scheduledTime;

    /** ISO-8601 string — client uses this to show "order placed at X" */
    @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm:ss")
    private final LocalDateTime createdAt;

    public PlaceOrderResponse(String orderId,
                              String status,
                              int finalAmount,
                              LocalDateTime scheduledTime,
                              LocalDateTime createdAt) {
        this.orderId       = orderId;
        this.status        = status;
        this.finalAmount   = finalAmount;
        this.scheduledTime = scheduledTime;
        this.createdAt     = createdAt;
    }

    public String getOrderId()                  { return orderId; }
    public String getStatus()                   { return status; }
    public int    getFinalAmount()              { return finalAmount; }
    public LocalDateTime getScheduledTime()     { return scheduledTime; }
    public LocalDateTime getCreatedAt()         { return createdAt; }
}