package com.quickserve.application.dto;

public class CartItemRequest {

    private String offeringId;
    private String extraId;   // nullable
    private int quantity;

    public String getOfferingId() { return offeringId; }
    public String getExtraId() { return extraId; }
    public int getQuantity() { return quantity; }
}