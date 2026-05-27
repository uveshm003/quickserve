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
 * The client sends validated cart summary data
 * along with scheduling and payment method.
 *
 * For ONLINE payments:
 * * backend creates Razorpay order
 * * webhook later confirms payment
 *
 * For COD:
 * * dispatch starts immediately
 */
public class PlaceOrderRequest {

    @NotBlank(message = "customerId is required")
    private String customerId;

    @NotBlank(message = "pincode is required")
    private String pincode;

    @NotBlank(message = "city is required")
    private String city;

    // ── Ordered Service ──────────────────────────────────────────────────────

    @NotBlank(message = "subcategoryId is required")
    private String subcategoryId;

    @NotBlank(message = "offeringId is required")
    private String offeringId;



    private String extraId;

    @Min(
            value = 1,
            message = "quantity must be at least 1"
    )
    private int quantity = 1;

    // ── Pricing Snapshot ────────────────────────────────────────────────────

    @NotNull(message = "unitPrice is required")
    private Integer unitPrice;

    @NotNull(message = "totalPrice is required")
    private Integer totalPrice;

    @NotNull(message = "tax is required")
    private Integer tax;

    @NotNull(message = "finalAmount is required")
    private Integer finalAmount;

    // ── Scheduling ──────────────────────────────────────────────────────────

    @NotNull(message = "scheduledTime is required")
    @JsonFormat(pattern = "yyyy-MM-dd'T'HH:mm:ss")
    private LocalDateTime scheduledTime;

    // ── Payment ─────────────────────────────────────────────────────────────

    @NotBlank(message = "paymentMethod is required")
    private String paymentMethod;

    private Boolean autoAssign;

    // ── Getters / Setters ───────────────────────────────────────────────────

    public String getCustomerId() {
        return customerId;
    }

    public void setCustomerId(String customerId) {
        this.customerId = customerId;
    }

    public String getPincode() {
        return pincode;
    }

    public void setPincode(String pincode) {
        this.pincode = pincode;
    }

    public String getCity() {
        return city;
    }

    public void setCity(String city) {
        this.city = city;
    }

    public String getSubcategoryId() {
        return subcategoryId;
    }

    public void setSubcategoryId(String subcategoryId) {
        this.subcategoryId = subcategoryId;
    }

    public String getOfferingId() {
        return offeringId;
    }

    public void setOfferingId(String offeringId) {
        this.offeringId = offeringId;
    }

    public String getExtraId() {
        return extraId;
    }

    public void setExtraId(String extraId) {
        this.extraId = extraId;
    }

    public int getQuantity() {
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public Integer getUnitPrice() {
        return unitPrice;
    }

    public void setUnitPrice(Integer unitPrice) {
        this.unitPrice = unitPrice;
    }

    public Integer getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(Integer totalPrice) {
        this.totalPrice = totalPrice;
    }

    public Integer getTax() {
        return tax;
    }

    public void setTax(Integer tax) {
        this.tax = tax;
    }

    public Integer getFinalAmount() {
        return finalAmount;
    }

    public void setFinalAmount(Integer finalAmount) {
        this.finalAmount = finalAmount;
    }

    public LocalDateTime getScheduledTime() {
        return scheduledTime;
    }

    public void setScheduledTime(
            LocalDateTime scheduledTime
    ) {
        this.scheduledTime = scheduledTime;
    }

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(
            String paymentMethod
    ) {
        this.paymentMethod = paymentMethod;
    }
    public Boolean getAutoAssign() {return autoAssign;}

    public void setAutoAssign(Boolean autoAssign){
        this.autoAssign=autoAssign;
    }

}
