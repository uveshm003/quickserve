package com.quickserve.infrastructure.persistence.jpa;

import com.quickserve.infrastructure.persistence.entity.OrderJpaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface OrderJpaRepository extends JpaRepository<OrderJpaEntity, String> {

    @Modifying
    @Query("UPDATE OrderJpaEntity o SET o.status = :status, o.partnerId = :partnerId WHERE o.id = :orderId")
    void updateDispatchResult(@Param("orderId") String orderId,
                              @Param("partnerId") String partnerId,
                              @Param("status") String status);

    @Modifying
    @Query("UPDATE OrderJpaEntity o SET o.status = :status WHERE o.id = :orderId")
    void updateStatus(@Param("orderId") String orderId,
                      @Param("status") String status);
}