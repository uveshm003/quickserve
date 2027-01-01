package com.quickserve.application.usecase;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.quickserve.application.dto.RazorpayWebhookRequest;
import com.quickserve.domain.entity.AppException;
import com.quickserve.domain.entity.Order;
import com.quickserve.domain.entity.Payment;
import com.quickserve.domain.port.FirebaseDispatchPort;
import com.quickserve.domain.port.OrderRepositoryPort;
import com.quickserve.domain.port.PaymentRepositoryPort;
import com.quickserve.infrastructure.payment.RazorpayService;
import com.quickserve.infrastructure.persistence.adapter.OrderPersistenceAdapter;
import com.quickserve.infrastructure.persistence.adapter.PaymentPersistenceAdapter;
import com.quickserve.infrastructure.persistence.jpa.OrderJpaRepository;
import com.quickserve.infrastructure.persistence.jpa.PaymentJpaRepository;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.orm.jpa.DataJpaTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import software.amazon.awssdk.services.sqs.SqsClient;

import java.time.LocalDateTime;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doNothing;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.times;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;

/** The webhook against a real (in-memory) database, so commits and rollbacks are real too. */
@DataJpaTest(properties = {
        "spring.jpa.hibernate.ddl-auto=create-drop",
        "spring.jpa.properties.hibernate.dialect=org.hibernate.dialect.H2Dialect"
})
@Transactional(propagation = Propagation.NOT_SUPPORTED)
@Import({
        HandleRazorpayWebhookUseCaseImpl.class,
        OrderPersistenceAdapter.class,
        PaymentPersistenceAdapter.class,
        ObjectMapper.class
})
class HandleRazorpayWebhookUseCaseTest {

    @Autowired
    private HandleRazorpayWebhookUseCase useCase;

    @Autowired
    private OrderRepositoryPort orders;

    @Autowired
    private PaymentRepositoryPort payments;

    @Autowired
    private OrderJpaRepository orderRows;

    @Autowired
    private PaymentJpaRepository paymentRows;

    @MockBean
    private FirebaseDispatchPort firebase;

    @MockBean
    private RazorpayService razorpayService;

    @MockBean
    private SqsClient sqsClient;

    @AfterEach
    void clear() {
        paymentRows.deleteAll();
        orderRows.deleteAll();
    }

    @Test
    void marksThePaymentAndTheOrderAsPaid() {
        save(Order.Status.PENDING);

        assertThat(useCase.execute(request("order_1")).isSuccess()).isTrue();

        assertPaid();
        verify(firebase).updatePaymentStatus("QS-1", "PAID");
    }

    @Test
    void handlesTheSameDeliveryOnlyOnce() {
        save(Order.Status.PENDING);

        useCase.execute(request("order_1"));
        assertThat(useCase.execute(request("order_1")).isSuccess()).isTrue();

        assertPaid();
        verify(firebase, times(1)).updatePaymentStatus("QS-1", "PAID");
    }

    @Test
    void processesTheNextDeliveryAfterAFailedOne() {
        save(Order.Status.PENDING);
        doThrow(new RuntimeException("Firebase is down"))
                .when(firebase).updatePaymentStatus(any(), any());

        assertThatThrownBy(() -> useCase.execute(request("order_1")))
                .hasMessage("Firebase is down");
        assertThat(payment().getPaymentStatus()).isEqualTo("PENDING");
        assertThat(order().getStatus()).isEqualTo(Order.Status.PENDING);

        doNothing().when(firebase).updatePaymentStatus(any(), any());
        useCase.execute(request("order_1"));
        assertPaid();
    }

    @Test
    void refusesAPaymentItDoesNotKnow() {
        save(Order.Status.PENDING);

        assertThatThrownBy(() -> useCase.execute(request("order_2")))
                .isInstanceOf(AppException.class);

        assertThat(payment().getPaymentStatus()).isEqualTo("PENDING");
        verifyNoInteractions(firebase);
    }

    private void assertPaid() {
        assertThat(payment().getPaymentStatus()).isEqualTo("PAID");
        assertThat(payment().getRazorpayPaymentId()).isEqualTo("pay_1");
        assertThat(order().getStatus()).isEqualTo(Order.Status.DISPATCHING);
        assertThat(order().getPaymentStatus()).isEqualTo(Order.PaymentStatus.PAID);
        assertThat(order().getPaymentRef()).isEqualTo("pay_1");
    }

    private Payment payment() {
        return payments.getByOrderId("QS-1").orElseThrow();
    }

    private Order order() {
        return orders.findById("QS-1").orElseThrow();
    }

    private void save(Order.Status status) {
        LocalDateTime now = LocalDateTime.now();
        orders.save(new Order("QS-1", "customer", "380015", "Ahmedabad", "[]", 1412, now, status,
                Order.PaymentStatus.PENDING, null, null, null, now, false, null));

        Payment payment = new Payment();
        payment.setPaymentId("payment-1");
        payment.setOrderId("QS-1");
        payment.setRazorpayOrderId("order_1");
        payment.setPaymentStatus("PENDING");
        payments.save(payment);
    }

    private static RazorpayWebhookRequest request(String razorpayOrderId) {
        RazorpayWebhookRequest request = new RazorpayWebhookRequest();
        request.setRazorpayOrderId(razorpayOrderId);
        request.setRazorpayPaymentId("pay_1");
        request.setRazorpaySignature("signature");
        return request;
    }
}
