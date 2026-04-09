package com.quickserve.application.usecase;

import com.quickserve.application.dto.*;
import com.quickserve.domain.entity.Banner;
import com.quickserve.domain.entity.CategoryTree;
import com.quickserve.domain.entity.OfferingCacheEntry;
import com.quickserve.domain.entity.Section;
import com.quickserve.domain.port.CatalogRepositoryPort;
import com.quickserve.domain.port.HomepageCachePort;
import com.quickserve.domain.port.OfferingCachePort;
import com.quickserve.application.dto.*;
import com.quickserve.domain.entity.*;
import com.quickserve.domain.port.*;
import org.springframework.stereotype.Service;

import java.util.*;
import java.util.stream.Collectors;

/**
 * Orchestrates the full homepage assembly.
 *
 * Cache strategy — each component has its own cache:
 *   banners:{city}     → banners list, TTL 24h
 *   sections:{city}    → sections skeleton (offering_ids only), TTL 24h
 *   category_tree      → full category+subcategory tree, TTL 24h
 *   offering:{id}      → per-offering enrichment data, TTL 30min
 *
 * On any cache miss → fetch from DB → store back in cache → return.
 * Redis down → fetch from DB directly, skip caching. App never crashes.
 *
 * Response: banners + sections (with enriched offerings) + categories.
 * mostBooked is removed — it is a section in the sections list itself.
 */
@Service
public class GetHomepageUseCaseImpl implements GetHomepageUseCase {

    private final HomepageCachePort homepageCachePort;
    private final OfferingCachePort offeringCachePort;
    private final CatalogRepositoryPort catalogRepositoryPort;

    public GetHomepageUseCaseImpl(HomepageCachePort homepageCachePort,
                                  OfferingCachePort offeringCachePort,
                                  CatalogRepositoryPort catalogRepositoryPort) {
        this.homepageCachePort = homepageCachePort;
        this.offeringCachePort = offeringCachePort;
        this.catalogRepositoryPort = catalogRepositoryPort;
    }

    @Override
    public HomepageResponse execute(String city) {

        // ── Step 1: Get banners (cache → DB fallback) ──────────────────────────
        List<Banner> banners = homepageCachePort.getBanners(city,
                () -> catalogRepositoryPort.findBannersByCity(city));

        // ── Step 2: Get sections skeleton (cache → DB fallback) ────────────────
        List<Section> sections = homepageCachePort.getSections(city,
                () -> catalogRepositoryPort.findSectionsByCity(city));

        // ── Step 3: Get category tree (cache → DB fallback) ────────────────────
        CategoryTree categoryTree = homepageCachePort.getCategoryTree(
                () -> catalogRepositoryPort.findCategoryTree());

        // ── Step 4: Collect all offering ids from sections (deduplicated) ───────
        List<String> allOfferingIds = sections.stream()
                .flatMap(s -> s.getOfferingIds().stream()).map(String::toUpperCase)
                .distinct()
                .collect(Collectors.toList());

        // ── Step 5: Bulk fetch offering caches (pipeline → DB fallback) ─────────
        Map<String, OfferingCacheEntry> offeringMap =
                offeringCachePort.bulkGet(allOfferingIds, city);

        // ── Step 6: Inline filter + enrich ────────────────────────────────────
        Map<String, OfferingDto> enrichedMap = buildEnrichedMap(offeringMap);

        // ── Step 7: Build section DTOs (drop empty, apply max_items) ──────────
        List<SectionDto> sectionDtos = buildSections(sections, enrichedMap);

        // ── Step 8: Build response ─────────────────────────────────────────────
        List<BannerDto> bannerDtos = banners.stream()
                .map(this::toBannerDto)
                .collect(Collectors.toList());

        List<CategoryTreeDto.CategoryDto> categoryDtos = toCategoryDtos(categoryTree);

        return new HomepageResponse(bannerDtos, sectionDtos, categoryDtos);
    }

    // ── Inline filter — 4 conditions, no separate class ──────────────────────

    private Map<String, OfferingDto> buildEnrichedMap(Map<String, OfferingCacheEntry> offeringMap) {
        Map<String, OfferingDto> result = new HashMap<>();
        for (Map.Entry<String, OfferingCacheEntry> entry : offeringMap.entrySet()) {
            OfferingCacheEntry o = entry.getValue();
            if (!o.isVisible()) continue;
            if (!"ACTIVE".equals(o.getSubcategoryStatus())) continue;
            if (!"ACTIVE".equals(o.getCategoryStatus())) continue;
            result.put(entry.getKey().toUpperCase(), toOfferingDto(o));
        }
        return result;
    }

    private List<SectionDto> buildSections(List<Section> sections,
                                           Map<String, OfferingDto> enrichedMap) {
        List<SectionDto> result = new ArrayList<>();
        for (Section section : sections) {
            List<OfferingDto> offerings = new ArrayList<>();
            for (String id : section.getOfferingIds()) {
                OfferingDto dto = enrichedMap.get(id.toUpperCase());
                if (dto == null) continue;
                offerings.add(dto);
                if (offerings.size() >= section.getMaxItems()) break;
            }
            if (offerings.isEmpty()) continue;  // drop empty sections
            result.add(new SectionDto(
                    section.getId(),
                    section.getTitle(),
                    section.getSubtitle(),
                    section.getDisplayOrder(),
                    offerings
            ));
        }
        return result;
    }

    // ── Inline mappers ────────────────────────────────────────────────────────

    private OfferingDto toOfferingDto(OfferingCacheEntry o) {
        return new OfferingDto(
                o.getId(),
                o.getName(),
                o.getImageUrl(),
                o.getStartingPrice(),
                o.getRatingAvg(),
                o.getBookingLabel(),
                o.getSubCategoryId()
        );
    }

    private BannerDto toBannerDto(Banner b) {
        return new BannerDto(
                b.getId(),
                b.getImageUrl(),
                b.getTitle(),
                b.getSubtitle(),
                b.getCtaLabel(),
                b.getNavigateType(),
                b.getNavigateValue(),
                b.getScrollToOfferingId(),
                b.getDisplayOrder()
        );
    }

    private List<CategoryTreeDto.CategoryDto> toCategoryDtos(CategoryTree tree) {
        return tree.getCategories().stream()
                .map(cat -> {
                    List<CategoryTreeDto.SubCategoryDto> subDtos = cat.getSubcategories().stream()
                            .map(sub -> new CategoryTreeDto.SubCategoryDto(
                                    sub.getId(),
                                    sub.getName(),
                                    sub.getImageUrl(),
                                    sub.getSortOrder()
                            ))
                            .collect(Collectors.toList());
                    return new CategoryTreeDto.CategoryDto(
                            cat.getId(),
                            cat.getName(),
                            cat.getImageUrl(),
                            cat.getSortOrder(),
                            subDtos
                    );
                })
                .collect(Collectors.toList());
    }
}