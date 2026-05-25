package com.quickserve.infrastructure.persistence.jpa;

import com.quickserve.infrastructure.persistence.entity.PartnerDispatchEventJpaEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface PartnerDispatchEventJpaRepository
        extends JpaRepository<PartnerDispatchEventJpaEntity, String> {

    Optional<PartnerDispatchEventJpaEntity> findByJobIdAndPartnerIdAndEventType(
            String jobId,
            String partnerId,
            String eventType
    );
}