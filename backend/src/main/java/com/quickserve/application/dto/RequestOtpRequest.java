package com.quickserve.application.dto;

public class RequestOtpRequest {

    private String mobileNumber;

    public RequestOtpRequest() {}

    public RequestOtpRequest(String mobileNumber) {
        this.mobileNumber = mobileNumber;
    }

    public String getMobileNumber() { return mobileNumber; }
    public void setMobileNumber(String mobileNumber) { this.mobileNumber = mobileNumber; }
}
