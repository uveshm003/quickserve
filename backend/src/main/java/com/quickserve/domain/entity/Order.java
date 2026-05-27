package com.quickserve.domain.entity;

import java.time.LocalDateTime;

/**
 * Core domain entity representing a placed order.
 * Immutable after creation except for status and partner assignment.
 * Status transitions are owned here — nothing outside should set status directly.
 */
public class Order {

    /**
     * Full lifecycle of an order.
     *
     * PENDING           → order saved, payment confirmed, SQS message not yet consumed
     * DISPATCHING       → Lambda picked up the SQS message, searching for partners
     * PARTNER_ASSIGNED  → partner locked in via Redis SETNX in Lambda
     * PARTNER_CONFIRMED → partner tapped "Accept" on their app
     * SERVICE_ONGOING   → partner tapped "Started" on arrival
     * COMPLETED         → partner tapped "Done", triggers rating prompt to customer
     * CANCELLED         → customer or system cancelled (see cancellation_reason in DB)
     */
    public enum Status {
        PENDING,
        DISPATCHING,
        PARTNER_ASSIGNED,
        PARTNER_CONFIRMED,
        SERVICE_ONGOING,
        COMPLETED,
        CANCELLED
    }

    /**
     * PAID    → payment gateway confirmed before order was saved
     * AWAITING → payment initiated but not yet confirmed (edge case / async gateway)
     * FAILED  → gateway returned failure; order should not proceed
     */
    public enum PaymentStatus {
        PENDING,
        PAID,
        AWAITING,
        FAILED
    }

    private final String id;
    private final String customerId;
    private final String pincode;
    private final String city;

    // what was ordered
    private final String subcategoryId;
    private final String offeringId;
    private final String extraId;      // nullable — null when offering has no extras
    private final int    quantity;

    // pricing snapshot — frozen at order time, never recomputed
    private final int unitPrice;
    private final int totalPrice;
    private final int tax;
    private final int finalAmount;

    // scheduling
    private final LocalDateTime scheduledTime;

    // mutable — updated by Lambda callbacks via status update endpoint
    private String        partnerId;    // null until PARTNER_ASSIGNED
    private Status        status;
    private PaymentStatus paymentStatus;
    private String        paymentRef;   // nullable — gateway transaction ref
    private LocalDateTime assignedAt;
    private String eventStatusHistory;

    private final LocalDateTime createdAt;
    private final Boolean autoAssign;

    public Order(String id,
                 String customerId,
                 String pincode,
                 String city,
                 String subcategoryId,
                 String offeringId,
                 String extraId,
                 int quantity,
                 int unitPrice,
                 int totalPrice,
                 int tax,
                 int finalAmount,
                 LocalDateTime scheduledTime,
                 Status status,
                 PaymentStatus paymentStatus,
                 String paymentRef,
                 String partnerId,
                 LocalDateTime assignedAt,
                 LocalDateTime createdAt,
                 Boolean autoAssign,
                 String eventStatusHistory) {

        this.id            = id;
        this.customerId    = customerId;
        this.pincode       = pincode;
        this.city          = city;
        this.subcategoryId = subcategoryId;
        this.offeringId    = offeringId;
        this.extraId       = extraId;
        this.quantity      = quantity;
        this.unitPrice     = unitPrice;
        this.totalPrice    = totalPrice;
        this.tax           = tax;
        this.finalAmount   = finalAmount;
        this.scheduledTime = scheduledTime;
        this.status        = status;
        this.paymentStatus = paymentStatus;
        this.paymentRef    = paymentRef;
        this.partnerId     = partnerId;
        this.assignedAt    =assignedAt;
        this.createdAt     = createdAt;
        this.autoAssign  =autoAssign;
        this.eventStatusHistory= eventStatusHistory;

    }

    // ── Domain behaviour ──────────────────────────────────────────────────────
    // These are called from Spring Boot side only.
    // Lambda writes back via the status-update REST endpoint.

    /** Called immediately after SQS publish succeeds. */
    public void markDispatching() {
        if (this.status != Status.PENDING) {
            throw new IllegalStateException(
                    "Order must be PENDING to start dispatching. Current: " + this.status);
        }
        this.status = Status.DISPATCHING;
    }

    /** Called by Lambda callback after Redis SETNX assignment wins. */
    public void assignPartner(String partnerId) {
        if (this.status != Status.DISPATCHING) {
            throw new IllegalStateException(
                    "Cannot assign partner when order is in state: " + this.status);
        }
        this.partnerId = partnerId;
        this.status    = Status.PARTNER_ASSIGNED;
    }

    /** Called when partner taps Accept on their app. */
    public void confirmByPartner() {
        if (this.status != Status.PARTNER_ASSIGNED) {
            throw new IllegalStateException(
                    "Cannot confirm — partner not yet assigned. Current: " + this.status);
        }
        this.status = Status.PARTNER_CONFIRMED;
    }

    /** Called when partner taps Started on arrival. */
    public void markOngoing() {
        if (this.status != Status.PARTNER_CONFIRMED) {
            throw new IllegalStateException(
                    "Cannot mark ongoing before partner confirms. Current: " + this.status);
        }
        this.status = Status.SERVICE_ONGOING;
    }

    /** Called when partner taps Done. Triggers rating flow on customer side. */
    public void complete() {
        if (this.status != Status.SERVICE_ONGOING) {
            throw new IllegalStateException(
                    "Cannot complete — service not yet ongoing. Current: " + this.status);
        }
        this.status = Status.COMPLETED;
    }

    /** Customer or system cancels. Caller is responsible for setting cancellation_reason in DB. */
    public void cancel() {
        if (this.status == Status.COMPLETED) {
            throw new IllegalStateException("Cannot cancel a completed order.");
        }
        this.status = Status.CANCELLED;
    }

    // ── Getters ───────────────────────────────────────────────────────────────

    public String getId()                      { return id; }
    public String getCustomerId()              { return customerId; }
    public String getPincode()                 { return pincode; }
    public String getCity()                    { return city; }
    public String getSubcategoryId()           { return subcategoryId; }
    public String getOfferingId()              { return offeringId; }
    public String getExtraId()                 { return extraId; }
    public int    getQuantity()                { return quantity; }
    public int    getUnitPrice()               { return unitPrice; }
    public int    getTotalPrice()              { return totalPrice; }
    public int    getTax()                     { return tax; }
    public int    getFinalAmount()             { return finalAmount; }
    public LocalDateTime getScheduledTime()    { return scheduledTime; }
    public String  getPartnerId()              { return partnerId; }
    public Status  getStatus()                 { return status; }
    public PaymentStatus getPaymentStatus()    { return paymentStatus; }
    public String  getPaymentRef()             { return paymentRef; }
    public LocalDateTime getAssignedAt()        { return assignedAt; }
    public LocalDateTime getCreatedAt()        { return createdAt; }
    public Boolean getAutoAssign()             { return autoAssign;}
    public String getEventStatusHistory()      { return eventStatusHistory;}
}