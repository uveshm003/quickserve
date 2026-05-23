package com.quickserve.application.usecase;

import com.quickserve.application.dto.RazorpayWebhookRequest;

public interface HandleRazorpayWebhookUseCase {


    void execute(
            RazorpayWebhookRequest request
    );


}
