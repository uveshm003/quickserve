package com.quickserve.infrastructure.persistence.adapter;

import com.quickserve.domain.entity.PartnerDispatchEvent;
import com.quickserve.domain.port.PartnerDispatchEventRepositoryPort;
import com.quickserve.infrastructure.persistence.entity.PartnerDispatchEventJpaEntity;
import com.quickserve.infrastructure.persistence.jpa.PartnerDispatchEventJpaRepository;
import com.quickserve.infrastructure.persistence.mapper.PartnerDispatchEventMapper;
import jakarta.transaction.Transactional;
import org.springframework.stereotype.Component;

import java.util.Optional;

@Component
public class PartnerDispatchEventPersistenceAdapter
        implements PartnerDispatchEventRepositoryPort {

    private final PartnerDispatchEventJpaRepository jpa;

    public PartnerDispatchEventPersistenceAdapter(
            PartnerDispatchEventJpaRepository jpa
    ) {
        this.jpa = jpa;
    }

    @Override
    @Transactional
    public PartnerDispatchEvent save(PartnerDispatchEvent event) {
        PartnerDispatchEventJpaEntity saved =
                jpa.save(PartnerDispatchEventMapper.toJpa(event));

        return PartnerDispatchEventMapper.toDomain(saved);
    }

    @Override
    public Optional<PartnerDispatchEvent> findByJobIdAndPartnerIdAndEventType(
            String jobId,
            String partnerId,
            PartnerDispatchEvent.EventType eventType
    ) {
        return jpa.findByJobIdAndPartnerIdAndEventType(
                        jobId,
                        partnerId,
                        eventType.name()
                )
                .map(PartnerDispatchEventMapper::toDomain);
    }
}