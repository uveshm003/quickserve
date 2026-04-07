package com.quickserve.application.usecase;

import com.quickserve.application.dto.HomepageResponse;
import com.quickserve.domain.entity.CategoryTree;
import com.quickserve.domain.entity.HomepageSkeleton;
import com.quickserve.domain.entity.OfferingCacheEntry;
import com.quickserve.domain.entity.Section;
import com.quickserveglobal.homepage.domain.entity.*;
import com.quickserve.domain.port.CatalogRepositoryPort;
import com.quickserve.domain.port.HomepageCachePort;
import com.quickserve.domain.port.OfferingCachePort;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class GetHomepageUseCaseImplTest {

    @Mock HomepageCachePort homepageCachePort;
    @Mock OfferingCachePort offeringCachePort;
    @Mock CatalogRepositoryPort catalogRepositoryPort;

    GetHomepageUseCaseImpl useCase;

    @BeforeEach
    void setUp() {
        useCase = new GetHomepageUseCaseImpl(homepageCachePort, offeringCachePort, catalogRepositoryPort);
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    private OfferingCacheEntry activeOffering(String id) {
        return new OfferingCacheEntry(id, "Service " + id, "https://img/" + id,
                new BigDecimal("299"), new BigDecimal("4.5"), "1.2k bookings",
                true, "sub-1", "cat-1", "ACTIVE", "ACTIVE");
    }

    private OfferingCacheEntry invisibleOffering(String id) {
        return new OfferingCacheEntry(id, "Service " + id, "https://img/" + id,
                new BigDecimal("299"), new BigDecimal("4.5"), "1.2k bookings",
                false, "sub-1", "cat-1", "ACTIVE", "ACTIVE");
    }

    private OfferingCacheEntry inactiveSubcatOffering(String id) {
        return new OfferingCacheEntry(id, "Service " + id, "https://img/" + id,
                new BigDecimal("299"), new BigDecimal("4.5"), "1.2k bookings",
                true, "sub-1", "cat-1", "INACTIVE", "ACTIVE");
    }

    private OfferingCacheEntry inactiveCategoryOffering(String id) {
        return new OfferingCacheEntry(id, "Service " + id, "https://img/" + id,
                new BigDecimal("299"), new BigDecimal("4.5"), "1.2k bookings",
                true, "sub-1", "cat-1", "ACTIVE", "INACTIVE");
    }

    private Section section(String id, List<String> offeringIds) {
        return new Section(id, "Section " + id, "Subtitle", offeringIds, 10, 0);
    }

    private HomepageSkeleton skeletonWith(List<Section> sections, List<String> mostBookedIds) {
        return new HomepageSkeleton("Bangalore", sections, List.of("banner-1"), mostBookedIds);
    }

    private void stubSkeleton(HomepageSkeleton skeleton) {
        when(homepageCachePort.getOrBuild(eq("Bangalore"), any())).thenReturn(skeleton);
    }

    private void stubBannersAndTree() {
        when(catalogRepositoryPort.findBannersByCity("Bangalore")).thenReturn(List.of());
        when(catalogRepositoryPort.findCategoryTree()).thenReturn(new CategoryTree(List.of()));
    }

    // ── Tests ─────────────────────────────────────────────────────────────────

    @Test
    @DisplayName("Cache hit — active offerings are enriched and returned")
    void activeOfferingsAreEnrichedAndReturned() {
        Section sec = section("s1", List.of("o1", "o2"));
        stubSkeleton(skeletonWith(List.of(sec), List.of("o1")));
        when(offeringCachePort.bulkGet(anyList())).thenReturn(Map.of(
                "o1", activeOffering("o1"),
                "o2", activeOffering("o2")
        ));
        stubBannersAndTree();

        HomepageResponse response = useCase.execute("Bangalore");

        assertThat(response.getSections()).hasSize(1);
        assertThat(response.getSections().get(0).getOfferings()).hasSize(2);
        assertThat(response.getMostBooked()).hasSize(1);
        assertThat(response.getMostBooked().get(0).getId()).isEqualTo("o1");
    }

    @Test
    @DisplayName("Invisible offerings (is_visible=false) are filtered out")
    void invisibleOfferingsAreFiltered() {
        Section sec = section("s1", List.of("o1", "o2"));
        stubSkeleton(skeletonWith(List.of(sec), List.of()));
        when(offeringCachePort.bulkGet(anyList())).thenReturn(Map.of(
                "o1", activeOffering("o1"),
                "o2", invisibleOffering("o2")
        ));
        stubBannersAndTree();

        HomepageResponse response = useCase.execute("Bangalore");

        assertThat(response.getSections().get(0).getOfferings()).hasSize(1);
        assertThat(response.getSections().get(0).getOfferings().get(0).getId()).isEqualTo("o1");
    }

    @Test
    @DisplayName("Offerings with INACTIVE subcategory are filtered out")
    void inactiveSubcategoryOfferingsAreFiltered() {
        Section sec = section("s1", List.of("o1", "o2"));
        stubSkeleton(skeletonWith(List.of(sec), List.of()));
        when(offeringCachePort.bulkGet(anyList())).thenReturn(Map.of(
                "o1", activeOffering("o1"),
                "o2", inactiveSubcatOffering("o2")
        ));
        stubBannersAndTree();

        HomepageResponse response = useCase.execute("Bangalore");

        assertThat(response.getSections().get(0).getOfferings()).hasSize(1);
        assertThat(response.getSections().get(0).getOfferings().get(0).getId()).isEqualTo("o1");
    }

    @Test
    @DisplayName("Offerings with INACTIVE category are filtered out")
    void inactiveCategoryOfferingsAreFiltered() {
        Section sec = section("s1", List.of("o1"));
        stubSkeleton(skeletonWith(List.of(sec), List.of()));
        when(offeringCachePort.bulkGet(anyList())).thenReturn(Map.of(
                "o1", inactiveCategoryOffering("o1")
        ));
        stubBannersAndTree();

        HomepageResponse response = useCase.execute("Bangalore");

        assertThat(response.getSections()).isEmpty();
    }

    @Test
    @DisplayName("Sections with zero offerings after filtering are dropped")
    void emptySectionsAreDropped() {
        Section sec1 = section("s1", List.of("o1"));   // will be filtered
        Section sec2 = section("s2", List.of("o2"));   // will pass
        stubSkeleton(skeletonWith(List.of(sec1, sec2), List.of()));
        when(offeringCachePort.bulkGet(anyList())).thenReturn(Map.of(
                "o1", invisibleOffering("o1"),
                "o2", activeOffering("o2")
        ));
        stubBannersAndTree();

        HomepageResponse response = useCase.execute("Bangalore");

        assertThat(response.getSections()).hasSize(1);
        assertThat(response.getSections().get(0).getId()).isEqualTo("s2");
    }

    @Test
    @DisplayName("max_items is respected per section")
    void maxItemsIsRespectedPerSection() {
        Section sec = new Section("s1", "Title", "Sub",
                List.of("o1", "o2", "o3", "o4", "o5"), 3, 0);
        stubSkeleton(skeletonWith(List.of(sec), List.of()));
        when(offeringCachePort.bulkGet(anyList())).thenReturn(Map.of(
                "o1", activeOffering("o1"),
                "o2", activeOffering("o2"),
                "o3", activeOffering("o3"),
                "o4", activeOffering("o4"),
                "o5", activeOffering("o5")
        ));
        stubBannersAndTree();

        HomepageResponse response = useCase.execute("Bangalore");

        assertThat(response.getSections().get(0).getOfferings()).hasSize(3);
    }

    @Test
    @DisplayName("Nil offering from pipeline (absent from map) triggers async rebuild and is skipped")
    void nilOfferingTriggersAsyncRebuildAndIsSkipped() {
        Section sec = section("s1", List.of("o1", "o2-nil"));
        stubSkeleton(skeletonWith(List.of(sec), List.of()));
        // o2-nil is absent — simulates Redis returning nil
        when(offeringCachePort.bulkGet(anyList())).thenReturn(Map.of(
                "o1", activeOffering("o1")
                // o2-nil absent → triggerAsyncRebuild already called inside bulkGet adapter
        ));
        stubBannersAndTree();

        HomepageResponse response = useCase.execute("Bangalore");

        assertThat(response.getSections().get(0).getOfferings()).hasSize(1);
        assertThat(response.getSections().get(0).getOfferings().get(0).getId()).isEqualTo("o1");
    }

    @Test
    @DisplayName("Offering ids are deduplicated before bulk fetch — sections + mostBooked overlap")
    void offeringIdsAreDeduplicated() {
        Section sec1 = section("s1", List.of("o1", "o2"));
        Section sec2 = section("s2", List.of("o2", "o3"));  // o2 duplicated
        stubSkeleton(skeletonWith(List.of(sec1, sec2), List.of("o1")));  // o1 also in mostBooked
        when(offeringCachePort.bulkGet(anyList())).thenAnswer(inv -> {
            List<String> ids = inv.getArgument(0);
            // Verify deduplication — should be 3 unique ids: o1, o2, o3
            assertThat(ids).containsExactlyInAnyOrder("o1", "o2", "o3");
            return Map.of(
                    "o1", activeOffering("o1"),
                    "o2", activeOffering("o2"),
                    "o3", activeOffering("o3")
            );
        });
        stubBannersAndTree();

        useCase.execute("Bangalore");
        // bulkGet assertion in lambda above validates deduplication
    }
}
