package com.quickserve.presentation;

import com.quickserve.application.dto.PaymentWebhookResponse;
import com.quickserve.application.dto.RazorpayWebhookRequest;
import com.quickserve.application.usecase.HandleRazorpayWebhookUseCase;
import com.quickserve.infrastructure.payment.RazorpayService;
import com.quickserve.infrastructure.security.CustomAuthenticationEntryPoint;
import com.quickserve.infrastructure.security.SecurityConfig;
import com.quickserve.infrastructure.security.service.JwtService;
import com.razorpay.RazorpayClient;
import com.razorpay.Utils;
import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.util.ReflectionTestUtils;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/** The webhook through the production security chain, with real signature checks. */
@WebMvcTest(
        controllers = PaymentWebhookController.class,
        properties = {
                "jwt.secret=test-only-secret-that-is-at-least-32-characters",
                "razorpay.key.id=test-key",
                "razorpay.key.secret=test-key-secret",
                "razorpay.webhook.secret=" + PaymentWebhookSecurityTest.SECRET
        }
)
@Import({
        SecurityConfig.class,
        CustomAuthenticationEntryPoint.class,
        JwtService.class,
        RazorpayService.class,
        PaymentWebhookSecurityTest.RazorpayClientConfig.class
})
class PaymentWebhookSecurityTest {

    static final String SECRET = "test-webhook-secret";

    private static final String WEBHOOK = "/api/v1/payments/webhook";

    private static final String CAPTURED = """
            {"event":"payment.captured","payload":{"payment":{"entity":{"id":"pay_1","order_id":"order_1"}}}}""";

    @TestConfiguration
    static class RazorpayClientConfig {
        @Bean
        RazorpayClient razorpayClient() throws Exception {
            return new RazorpayClient("test-key", "test-key-secret");
        }
    }

    @Autowired
    private MockMvc mvc;

    @Autowired
    private RazorpayService razorpayService;

    @MockBean
    private HandleRazorpayWebhookUseCase useCase;

    @Test
    void acceptsASignedCallWithoutAJwt() throws Exception {
        when(useCase.execute(any())).thenReturn(
                new PaymentWebhookResponse(true, "ok", "QS-1", "pay_1"));

        mvc.perform(webhook(CAPTURED).header("X-Razorpay-Signature", sign(CAPTURED)))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.orderId").value("QS-1"));

        ArgumentCaptor<RazorpayWebhookRequest> request =
                ArgumentCaptor.forClass(RazorpayWebhookRequest.class);
        verify(useCase).execute(request.capture());
        assertThat(request.getValue().getRazorpayOrderId()).isEqualTo("order_1");
        assertThat(request.getValue().getRazorpayPaymentId()).isEqualTo("pay_1");
    }

    @Test
    void rejectsACallWithoutASignature() throws Exception {
        mvc.perform(webhook(CAPTURED)).andExpect(status().isBadRequest());
        verifyNoInteractions(useCase);
    }

    @Test
    void rejectsABodyThatWasChangedAfterSigning() throws Exception {
        mvc.perform(webhook(CAPTURED.replace("order_1", "order_2"))
                        .header("X-Razorpay-Signature", sign(CAPTURED)))
                .andExpect(status().isBadRequest());
        verifyNoInteractions(useCase);
    }

    @Test
    void rejectsEveryCallWhenNoWebhookSecretIsSet() throws Exception {
        ReflectionTestUtils.setField(razorpayService, "webhookSecret", "");
        try {
            mvc.perform(webhook(CAPTURED).header("X-Razorpay-Signature", sign(CAPTURED)))
                    .andExpect(status().isBadRequest());
            mvc.perform(webhook(CAPTURED).header("X-Razorpay-Signature", ""))
                    .andExpect(status().isBadRequest());
        } finally {
            ReflectionTestUtils.setField(razorpayService, "webhookSecret", SECRET);
        }
        verifyNoInteractions(useCase);
    }

    @Test
    void ignoresOtherEvents() throws Exception {
        String failed = "{\"event\":\"payment.failed\"}";
        mvc.perform(webhook(failed).header("X-Razorpay-Signature", sign(failed)))
                .andExpect(status().isOk());
        verifyNoInteractions(useCase);
    }

    @Test
    void keepsEverythingElseBehindTheJwt() throws Exception {
        mvc.perform(get(WEBHOOK)).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/payments/options")).andExpect(status().isUnauthorized());
        mvc.perform(post("/api/v1/orders/place")).andExpect(status().isUnauthorized());
    }

    private static MockHttpServletRequestBuilder webhook(String body) {
        return post(WEBHOOK).contentType(MediaType.APPLICATION_JSON).content(body);
    }

    private static String sign(String body) throws Exception {
        return Utils.getHash(body, SECRET);
    }
}
