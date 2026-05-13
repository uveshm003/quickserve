package com.quickserve.application.dto;

import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

import java.time.LocalDateTime;

/**
 * Request body for POST /api/v1/orders/place.
 *
 * The client sends the validated cart summary fields (from /cart/validate)
 * plus scheduling and payment context.
 *
 * Payment is assumed complete before this call — gateway handled externally.
 * paymentRef is the transaction ID returned by the gateway.
 */
public class PlaceOrderRequest {

    @NotBlank(message = "customerId is required")
    private String customerId;

    @NotBlank(message = "pincode is required")
    @Pattern(regexp = "\\d{6}", message = "pincode must be exactly 6 digits")
    private String pincode;

    @NotBlank(message = "city is required")
    private String city;

    // ── What was ordered ──────────────────────────────────────────────────────

    @NotBlank(message = "subcategoryId is required")
    private String subcategoryId;

    @NotBlank(message = "offeringId is required")
    private String offeringId;

    private String extraId;   // nullable — null when offering has no extras

    @Min(value = 1, message = "quantity must be at least 1")
    private int quantity = 1;

    // ── Pricing snapshot from /cart/validate ─────────────────────────────────
    // These values come straight from CartSummary — never recomputed here.

    @NotNull(message = "unitPrice is required")
    private Integer unitPrice;

    @NotNull(message = "totalPrice is required")
    private Integer totalPrice;

    @NotNull(message = "tax is required")
    private Integer tax;

    @NotNull(message = "finalAmount is required")
    private Integer finalAmount;

    // ── Scheduling ────────────────────────────────────────────────────────────

    @NotNull(message = "scheduledTime is required")
    @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm:ss")
    private LocalDateTime scheduledTime;

    // ── Payment ───────────────────────────────────────────────────────────────

    @NotBlank(message = "paymentRef is required")
    private String paymentRef;   // gateway transaction ID — presence = payment confirmed

    // ── Getters / Setters ─────────────────────────────────────────────────────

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

    public Integer getUnitPrice()              { return unitPrice; }
    public void    setUnitPrice(Integer v)     { this.unitPrice = v; }

    public Integer getTotalPrice()             { return totalPrice; }
    public void    setTotalPrice(Integer v)    { this.totalPrice = v; }

    public Integer getTax()                    { return tax; }
    public void    setTax(Integer v)           { this.tax = v; }

    public Integer getFinalAmount()            { return finalAmount; }
    public void    setFinalAmount(Integer v)   { this.finalAmount = v; }

    public LocalDateTime getScheduledTime()            { return scheduledTime; }
    public void          setScheduledTime(LocalDateTime v) { this.scheduledTime = v; }

    public String getPaymentRef()              { return paymentRef; }
    public void   setPaymentRef(String v)      { this.paymentRef = v; }
}