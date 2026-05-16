package com.quickserve.application.usecase;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.quickserve.application.dto.PlaceOrderRequest;
import com.quickserve.application.dto.PlaceOrderResponse;
import com.quickserve.domain.entity.AppException;
import com.quickserve.domain.entity.Order;
import com.quickserve.domain.port.OrderRepositoryPort;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import software.amazon.awssdk.services.sqs.SqsClient;
import software.amazon.awssdk.services.sqs.model.SendMessageRequest;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/**
 * Place Order use case.
 *
 * Responsibilities (Spring Boot side only):
 *  1. Build Order domain entity with status PENDING + payment PAID
 *  2. Persist to MySQL
 *  3. Mark order DISPATCHING
 *  4. Publish dispatch message to SQS
 *  5. Return slim response — Firestore handles all real-time updates from here
 *
 * Everything after SQS publish is owned by AWS Lambda.
 */
@Service
public class PlaceOrderUseCaseImpl implements PlaceOrderUseCase {

    private static final Logger log = LoggerFactory.getLogger(PlaceOrderUseCaseImpl.class);

    private final OrderRepositoryPort orderRepository;
    private final SqsClient           sqsClient;
    private final ObjectMapper        objectMapper;

    @Value("${quickserve.sqs.dispatch-queue-url}")
    private String dispatchQueueUrl;

    public PlaceOrderUseCaseImpl(OrderRepositoryPort orderRepository,
                                 SqsClient sqsClient,
                                 ObjectMapper objectMapper) {
        this.orderRepository = orderRepository;
        this.sqsClient       = sqsClient;
        this.objectMapper    = objectMapper;
    }

    @Override
    public PlaceOrderResponse execute(PlaceOrderRequest req) {

        // ── Step 1: Build and persist order ───────────────────────────────────
        String orderId = UUID.randomUUID().toString();// we have to write a function for generating order id
        LocalDateTime now = LocalDateTime.now();

        Order order = new Order(
                orderId,
                req.getCustomerId(),
                req.getPincode(),
                req.getCity(),
                req.getSubcategoryId(),
                req.getOfferingId(),
                req.getExtraId(),
                req.getQuantity() <= 0 ? 1 : req.getQuantity(),
                req.getUnitPrice(),
                req.getTotalPrice(),
                req.getTax(),
                req.getFinalAmount(),
                req.getScheduledTime(),
                Order.Status.PENDING,
                Order.PaymentStatus.PAID,   // payment confirmed before this call
                req.getPaymentRef(),
                null,                       // partnerId — null until Lambda assigns
                now
        );

        order = orderRepository.save(order);
        log.info("Order saved — orderId={} customerId={}", orderId, req.getCustomerId());

        // ── Step 2: Mark DISPATCHING ──────────────────────────────────────────
        order.markDispatching();
        orderRepository.updateStatus(orderId, Order.Status.DISPATCHING);

        // ── Step 3: Publish to SQS ────────────────────────────────────────────
       publishDispatchMessage(order);
        log.info("Dispatch message published to SQS — orderId={}", orderId);

        // ── Step 4: Return slim response ──────────────────────────────────────
        return new PlaceOrderResponse(
                orderId,
                Order.Status.DISPATCHING.name(),
                req.getFinalAmount(),
                req.getScheduledTime(),
                now
        );
    }

    // ── Private ───────────────────────────────────────────────────────────────

    private void publishDispatchMessage(Order order) {
        // Build the SQS message body — this is what Lambda receives
        Map<String, Object> message = new HashMap<>();
        message.put("orderId",        order.getId());
        message.put("customerId",     order.getCustomerId());
        message.put("subcategoryId",  order.getSubcategoryId());
        message.put("offeringId",     order.getOfferingId());
        message.put("extraId",        order.getExtraId());
        message.put("pincode",        order.getPincode());
        message.put("city",           order.getCity());
        message.put("scheduledTime",  order.getScheduledTime().toString());
        message.put("finalAmount",    order.getFinalAmount());
        message.put("paymentRef",     order.getPaymentRef());

        try {
            String body = objectMapper.writeValueAsString(message);

            SendMessageRequest sendRequest = SendMessageRequest.builder()
                    .queueUrl(dispatchQueueUrl)
                    .messageBody(body)
                    // MessageGroupId not needed for standard queue.
                    // If you use a FIFO queue, uncomment below:
                    // .messageGroupId(order.getPincode())
                    // .messageDeduplicationId(order.getId())
                    .build();

            sqsClient.sendMessage(sendRequest);

        } catch (JsonProcessingException e) {
            // This should never happen — all fields are primitives or strings.
            // If it does, order is already saved as DISPATCHING — Lambda DLQ handles it.
            log.error("Failed to serialize SQS message for orderId={}", order.getId(), e);
            throw new AppException("SQS_SERIALIZATION_ERROR",
                    "Failed to publish order to dispatch queue",
                    order.getId());
        } catch (Exception e) {
            log.error("SQS publish failed for orderId={}", order.getId(), e);
            throw new AppException("SQS_PUBLISH_FAILED",
                    "Dispatch queue unavailable. Please try again.",
                    order.getId());
        }
    }
}