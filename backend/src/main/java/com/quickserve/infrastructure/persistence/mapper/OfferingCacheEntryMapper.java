package com.quickserve.infrastructure.persistence.mapper;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.quickserve.domain.entity.OfferingCacheEntry;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

/**
 * Maps native query Object[] rows to OfferingCacheEntry domain entity.
 * Column order matches ServiceOfferingJpaRepository.findOfferingWithCategoryChain():
 *
 * Index: 0=id, 1=name, 2=image_url, 3=extras(JSON), 4=rating_avg,
 *        5=booking_label, 6=offering_status, 7=sub_category_id,
 *        8=category_id, 9=subcat_status, 10=category_status
 *
 * Status resolution (top-down at cache build time):
 *   is_visible = offering ACTIVE AND subcat ACTIVE AND category ACTIVE
 */
@Component
public class OfferingCacheEntryMapper {

    private static final Logger log = LoggerFactory.getLogger(OfferingCacheEntryMapper.class);
    private static final TypeReference<List<Map<String, Object>>> EXTRAS_TYPE = new TypeReference<>() {};

    private final ObjectMapper objectMapper;

    public OfferingCacheEntryMapper(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    public OfferingCacheEntry toCacheEntry(Object[] row) {
        String id              = str(row[0]);
        String name            = str(row[1]);
        String imageUrl        = str(row[2]);
        String extrasJson      = str(row[3]);
        BigDecimal ratingAvg   = toBigDecimal(row[4]);
        String bookingLabel    = str(row[5]);
        String offeringStatus  = str(row[6]);
        String subCategoryId   = str(row[7]);
        String categoryId      = str(row[8]);
        String subcatStatus    = str(row[9]);
        String categoryStatus  = str(row[10]);

        boolean isVisible = "ACTIVE".equals(offeringStatus)
                && "ACTIVE".equals(subcatStatus)
                && "ACTIVE".equals(categoryStatus);

        BigDecimal startingPrice = extractStartingPrice(extrasJson, id);

        return new OfferingCacheEntry(
                id, name, imageUrl,
                startingPrice, ratingAvg, bookingLabel,
                isVisible,
                subCategoryId, categoryId,
                subcatStatus, categoryStatus
        );
    }

    // ── Private helpers ───────────────────────────────────────────────────────

    /**
     * Parses extras JSON array and returns minimum price.
     * Expected shape: [{"label": "Basic", "price": 299}, ...]
     */
    private BigDecimal extractStartingPrice(String extrasJson, String offeringId) {
        if (extrasJson == null || extrasJson.isBlank() || "null".equals(extrasJson)) {
            return BigDecimal.ZERO;
        }
        try {
            List<Map<String, Object>> options = objectMapper.readValue(extrasJson, EXTRAS_TYPE);
            return options.stream()
                    .filter(opt -> opt.containsKey("price") && opt.get("price") != null)
                    .map(opt -> new BigDecimal(opt.get("price").toString()))
                    .filter(p -> p.compareTo(BigDecimal.ZERO) > 0)
                    .min(BigDecimal::compareTo)
                    .orElse(BigDecimal.ZERO);
        } catch (Exception e) {
            log.warn("Failed to parse extras for offeringId={} — defaulting price to 0", offeringId);
            return BigDecimal.ZERO;
        }
    }

    private String str(Object o) {
        return o == null ? null : o.toString();
    }

    private BigDecimal toBigDecimal(Object o) {
        if (o == null) return BigDecimal.ZERO;
        try { return new BigDecimal(o.toString()); }
        catch (Exception e) { return BigDecimal.ZERO; }
    }
}