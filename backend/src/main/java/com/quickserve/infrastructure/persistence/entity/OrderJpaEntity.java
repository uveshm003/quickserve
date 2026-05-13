package com.quickserve.infrastructure.persistence.entity;

import jakarta.persistence.*;
import java.time.LocalDateTime;

/**
 * JPA entity mapping to the `orders` table.
 * Keep in infrastructure layer — never expose to domain or application.
 */
@Entity
@Table(name = "orders")
public class OrderJpaEntity {

    @Id
    @Column(name = "id", length = 36, nullable = false)
    private String id;

    @Column(name = "customer_id", nullable = false, length = 36)
    private String customerId;

    @Column(name = "pincode", nullable = false, length = 6)
    private String pincode;

    @Column(name = "city", nullable = false, length = 50)
    private String city;

    @Column(name = "subcategory_id", nullable = false, length = 36)
    private String subcategoryId;

    @Column(name = "offering_id", nullable = false, length = 36)
    private String offeringId;

    @Column(name = "extra_id", length = 36)
    private String extraId;

    @Column(name = "quantity", nullable = false)
    private int quantity;

    @Column(name = "unit_price", nullable = false)
    private int unitPrice;

    @Column(name = "total_price", nullable = false)
    private int totalPrice;

    @Column(name = "tax", nullable = false)
    private int tax;

    @Column(name = "final_amount", nullable = false)
    private int finalAmount;

    @Column(name = "scheduled_time", nullable = false)
    private LocalDateTime scheduledTime;

    @Column(name = "partner_id", length = 10)
    private String partnerId;

    /**
     * Stored as VARCHAR(30) — matches Order.Status enum names exactly:
     * PENDING | DISPATCHING | PARTNER_ASSIGNED | PARTNER_CONFIRMED |
     * SERVICE_ONGOING | COMPLETED | CANCELLED
     */
    @Column(name = "status", nullable = false, length = 30)
    private String status;

    /**
     * PAID | AWAITING | FAILED
     */
    @Column(name = "payment_status", nullable = false, length = 20)
    private String paymentStatus;

    @Column(name = "payment_ref", length = 100)
    private String paymentRef;

    @Column(name = "cancellation_reason", length = 100)
    private String cancellationReason;   // NO_PARTNERS_FOUND | CUSTOMER_CANCELLED | etc.

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at", nullable = false)
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        if (createdAt == null) createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    // ── Getters / Setters ─────────────────────────────────────────────────────

    public String getId()                      { return id; }
    public void   setId(String id)             { this.id = id; }

    public String getCustomerId()              { return customerId; }
    public void   setCustomerId(String v)      { this.customerId = v; }

    public String getPincode()                 { return pincode; }
    public void   setPincode(String v)         { this.pincode = v; }

    public String getCity()                    { return city; }
    public void   setCity(String v)            { this.city = v; }

    public String getSubcategoryId()           { return subcategoryId; }
    public void   setSubcategoryId(String v)   { this.subcategoryId = v; }

    public String getOfferingId()              { return offeringId; }
    public void   setOfferingId(String v)      { this.offeringId = v; }

    public String getExtraId()                 { return extraId; }
    public void   setExtraId(String v)         { this.extraId = v; }

    public int    getQuantity()                { return quantity; }
    public void   setQuantity(int v)           { this.quantity = v; }

    public int    getUnitPrice()               { return unitPrice; }
    public void   setUnitPrice(int v)          { this.unitPrice = v; }

    public int    getTotalPrice()              { return totalPrice; }
    public void   setTotalPrice(int v)         { this.totalPrice = v; }

    public int    getTax()                     { return tax; }
    public void   setTax(int v)                { this.tax = v; }

    public int    getFinalAmount()             { return finalAmount; }
    public void   setFinalAmount(int v)        { this.finalAmount = v; }

    public LocalDateTime getScheduledTime()            { return scheduledTime; }
    public void          setScheduledTime(LocalDateTime v) { this.scheduledTime = v; }

    public String getPartnerId()               { return partnerId; }
    public void   setPartnerId(String v)       { this.partnerId = v; }

    public String getStatus()                  { return status; }
    public void   setStatus(String v)          { this.status = v; }

    public String getPaymentStatus()           { return paymentStatus; }
    public void   setPaymentStatus(String v)   { this.paymentStatus = v; }

    public String getPaymentRef()              { return paymentRef; }
    public void   setPaymentRef(String v)      { this.paymentRef = v; }

    public String getCancellationReason()              { return cancellationReason; }
    public void   setCancellationReason(String v)      { this.cancellationReason = v; }

    public LocalDateTime getCreatedAt()                { return createdAt; }
    public void          setCreatedAt(LocalDateTime v) { this.createdAt = v; }

    public LocalDateTime getUpdatedAt()                { return updatedAt; }
    public void          setUpdatedAt(LocalDateTime v) { this.updatedAt = v; }
}