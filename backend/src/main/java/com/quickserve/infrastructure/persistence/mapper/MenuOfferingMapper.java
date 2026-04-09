package com.quickserve.infrastructure.persistence.mapper;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.quickserve.domain.entity.MenuOffering;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.Collections;
import java.util.List;
import java.util.Map;

/**
 * Maps native query Object[] rows to MenuOffering domain entity.
 *
 * Column order matches ServiceOfferingJpaRepository.findActiveOfferingsBySubCategory():
 * 0=id, 1=name, 2=description, 3=image_url, 4=extras(JSON),
 * 5=offering_content(JSON), 6=rating_avg, 7=booking_count,
 * 8=booking_label, 9=status, 10=sub_category_id, 11=sort_order
 */
@Component
public class MenuOfferingMapper {

    private static final Logger log = LoggerFactory.getLogger(MenuOfferingMapper.class);
    private static final TypeReference<List<Map<String, Object>>> LIST_MAP = new TypeReference<>() {};
    private static final TypeReference<Map<String, Object>> MAP_TYPE = new TypeReference<>() {};

    private final ObjectMapper objectMapper;

    public MenuOfferingMapper(ObjectMapper objectMapper) {
        this.objectMapper = objectMapper;
    }

    public MenuOffering toDomain(Object[] row) {
        String id              = str(row[0]);
        String name            = str(row[1]);
        String description     = str(row[2]);
        String imageUrl        = str(row[3]);
        String extrasJson      = str(row[4]);
        String contentJson     = str(row[5]);
        BigDecimal ratingAvg   = toBigDecimal(row[6]);
        int bookingCount       = toInt(row[7]);
        String bookingLabel    = str(row[8]);
        String status          = str(row[9]);
        String subCategoryId   = str(row[10]);
        int sortOrder          = toInt(row[11]);

        List<Map<String, Object>> extras = parseListMap(extrasJson, "extras", id);
        Map<String, Object> content      = parseMap(contentJson, "offering_content", id);

        return new MenuOffering(id, name, description, imageUrl,
                ratingAvg, bookingCount, bookingLabel, status,
                subCategoryId, sortOrder, extras, content);
    }

    public List<MenuOffering> toDomainList(List<Object[]> rows) {
        return rows.stream().map(this::toDomain).toList();
    }

    // ── Helpers ───────────────────────────────────────────────────────────────


    private List<Map<String, Object>> parseListMap(String json, String field, String id) {

        if (json == null || json.isBlank() || "null".equalsIgnoreCase(json)) {
            return Collections.emptyList();
        }

        try {
            // JSON is object → convert values to list
            Map<String, Map<String, Object>> map =
                    objectMapper.readValue(json, new TypeReference<>() {});

            return map.values().stream().toList();

        } catch (Exception e) {
            log.warn("Failed to parse {} for offeringId={}", field, id);
            return Collections.emptyList();
        }
    }

    private Map<String, Object> parseMap(String json, String field, String id) {
        if (json == null || json.isBlank() || "null".equals(json)) return Collections.emptyMap();
        try {
            return objectMapper.readValue(json, MAP_TYPE);
        } catch (Exception e) {
            log.warn("Failed to parse {} for offeringId={}", field, id);
            return Collections.emptyMap();
        }
    }

    private String str(Object o) { return o == null ? null : o.toString(); }

    private BigDecimal toBigDecimal(Object o) {
        if (o == null) return BigDecimal.ZERO;
        try { return new BigDecimal(o.toString()); } catch (Exception e) { return BigDecimal.ZERO; }
    }

    private int toInt(Object o) {
        if (o == null) return 0;
        if (o instanceof Number) return ((Number) o).intValue();
        try { return Integer.parseInt(o.toString()); } catch (Exception e) { return 0; }
    }
}