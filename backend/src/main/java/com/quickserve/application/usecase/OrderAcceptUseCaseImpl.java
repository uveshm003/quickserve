package com.quickserve.application.usecase;

import com.quickserve.application.dto.OrderAcceptRequest;
import com.quickserve.application.dto.OrderAcceptResponse;
import com.quickserve.domain.entity.Action;
import com.quickserve.domain.entity.AppException;
import com.quickserve.domain.entity.Order;
import com.quickserve.domain.entity.Partner;
import com.quickserve.domain.entity.PartnerDispatchEvent;
import com.quickserve.domain.port.OrderRepositoryPort;
import com.quickserve.domain.port.PartnerDispatchEventRepositoryPort;
import com.quickserve.domain.port.PartnerRepositoryPort;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
public class OrderAcceptUseCaseImpl implements OrderAcceptUseCase {

    private final OrderRepositoryPort orderRepository;
    private final PartnerRepositoryPort partnerRepository;
    private final PartnerDispatchEventRepositoryPort dispatchEventRepository;

    public OrderAcceptUseCaseImpl(
            OrderRepositoryPort orderRepository,
            PartnerRepositoryPort partnerRepository,
            PartnerDispatchEventRepositoryPort dispatchEventRepository
    ) {
        this.orderRepository = orderRepository;
        this.partnerRepository = partnerRepository;
        this.dispatchEventRepository = dispatchEventRepository;
    }

    @Override
    @Transactional
    public OrderAcceptResponse execute(OrderAcceptRequest request) {

        validateRequest(request);

        String partnerId = request.getPartnerId();

        validatePartner(partnerId);

        validateDispatchReceived(request.getJobId(), partnerId);

        Order order = validateOrder(request.getJobId());

        if (request.getAction() == Action.REJECT) {
            return handleReject(order, request, partnerId);
        }

        return handleAccept(order, request, partnerId);
    }

    private void validateRequest(OrderAcceptRequest request) {
        if (request.getPartnerId() == null || request.getPartnerId().isBlank()) {
            throw new AppException(
                    "PARTNER_ID_REQUIRED",
                    "Partner ID is required",
                    "Request payload missing partnerId"
            );
        }

        if (request.getJobId() == null || request.getJobId().isBlank()) {
            throw new AppException(
                    "JOB_ID_REQUIRED",
                    "Job ID is required",
                    "Request payload missing jobId"
            );
        }

        if (request.getAction() == null) {
            throw new AppException(
                    "INVALID_ACTION",
                    "Action is required",
                    "Accepted values: ACCEPT, REJECT"
            );
        }
    }

    private void validatePartner(String partnerId) {
        Optional<Partner> partnerOpt = partnerRepository.findByPartnerId(partnerId);

        if (partnerOpt.isEmpty()) {
            throw new AppException(
                    "PARTNER_INVALID",
                    "Partner not found",
                    "No partner exists for partnerId: " + partnerId
            );
        }

        Partner partner = partnerOpt.get();

        if (!"Active".equalsIgnoreCase(partner.getActiveStatus())) {
            throw new AppException(
                    "PARTNER_INACTIVE",
                    "Partner account is inactive",
                    "Partner activeStatus = " + partner.getActiveStatus()
            );
        }
    }

    private void validateDispatchReceived(String jobId, String partnerId) {
        Optional<PartnerDispatchEvent> event =
                dispatchEventRepository.findByJobIdAndPartnerIdAndEventType(
                        jobId,
                        partnerId,
                        PartnerDispatchEvent.EventType.NOTIFIED
                );

        if (event.isEmpty()) {
            throw new AppException(
                    "JOB_NOT_DISPATCHED_TO_PARTNER",
                    "Job was not dispatched to this partner",
                    "jobId=" + jobId + ", partnerId=" + partnerId
            );
        }
    }

    private Order validateOrder(String orderId) {
        Optional<Order> orderOpt = orderRepository.findById(orderId);

        if (orderOpt.isEmpty()) {
            throw new AppException(
                    "JOB_NOT_FOUND",
                    "Job not found",
                    "No order exists for id: " + orderId
            );
        }

        Order order = orderOpt.get();

        if (order.getStatus() != Order.Status.DISPATCHING) {
            throw new AppException(
                    "JOB_EXPIRED",
                    "Job is no longer available",
                    "Order status = " + order.getStatus()
            );
        }

        if (order.getPartnerId() != null) {
            throw new AppException(
                    "JOB_ALREADY_ASSIGNED",
                    "Job already assigned",
                    "Assigned partnerId = " + order.getPartnerId()
            );
        }

        return order;
    }

    private OrderAcceptResponse handleReject(
            Order order,
            OrderAcceptRequest request,
            String partnerId
    ) {

        dispatchEventRepository.updateEventType(
                request.getJobId(),
                partnerId,
                PartnerDispatchEvent.EventType.NOTIFIED,
                PartnerDispatchEvent.EventType.REJECTED
        );

        return new OrderAcceptResponse(
                true,
                "REJECTED",
                "Order rejected successfully",
                order.getId(),
                partnerId
        );
    }

    private OrderAcceptResponse handleAccept(
            Order order,
            OrderAcceptRequest request,
            String partnerId
    ) {

        dispatchEventRepository.updateEventType(
                request.getJobId(),
                partnerId,
                PartnerDispatchEvent.EventType.NOTIFIED,
                PartnerDispatchEvent.EventType.ACCEPTED
        );

        int updatedRows = orderRepository.assignPartnerAtomically(
                order.getId(),
                partnerId,
                request.getRequestedTime()
        );

        if (updatedRows == 1) {
            dispatchEventRepository.updateEventType(
                    request.getJobId(),
                    partnerId,
                    PartnerDispatchEvent.EventType.ACCEPTED,
                    PartnerDispatchEvent.EventType.ASSIGNED
            );

            return new OrderAcceptResponse(
                    true,
                    "ASSIGNED",
                    "Order assigned successfully",
                    order.getId(),
                    partnerId
            );
        }

        dispatchEventRepository.updateEventType(
                request.getJobId(),
                partnerId,
                PartnerDispatchEvent.EventType.ACCEPTED,
                PartnerDispatchEvent.EventType.LOST
        );

        return new OrderAcceptResponse(
                false,
                "LOST",
                "Job already assigned",
                order.getId(),
                partnerId
        );
    }
}