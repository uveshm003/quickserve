package com.quickserve.domain.entity;

public class CartItemValidated {

    private final String offeringId;
    private final String extraId; // nullable
    private final int quantity;
    private final int unitPrice;
    private final int totalPrice;
    private final int tax;
    private final int finalPrice;

    public CartItemValidated(String offeringId,
                             String extraId,
                             int quantity,
                             int unitPrice,
                             int totalPrice,
                             int tax,
                             int finalPrice) {
        this.offeringId = offeringId;
        this.extraId = extraId;
        this.quantity = quantity;
        this.unitPrice = unitPrice;
        this.totalPrice = totalPrice;
        this.tax = tax;
        this.finalPrice = finalPrice;
    }

    public String getOfferingId() { return offeringId; }
    public String getExtraId() { return extraId; }
    public int getQuantity() { return quantity; }
    public int getUnitPrice() { return unitPrice; }
    public int getTotalPrice() { return totalPrice; }
    public int getTax() { return tax; }
    public int getFinalPrice() { return finalPrice; }
}