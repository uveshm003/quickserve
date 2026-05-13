package com.quickserve.domain.port;

import com.quickserve.domain.entity.Order;

import java.util.Optional;

/**
 * Persistence port for orders.
 * Implemented by OrderPersistenceAdapter (JPA).
 */
public interface OrderRepositoryPort {

    /** Persist a new order. Returns the saved entity mapped back to domain. */
    Order save(Order order);

    Optional<Order> findById(String orderId);

    /**
     * Called by Lambda status-update callback.
     * Updates status only — does not touch other fields.
     */
    void updateStatus(String orderId, Order.Status status);

    /**
     * Called by Lambda after partner assignment.
     * Sets partner_id + status = PARTNER_ASSIGNED in one update.
     */
}