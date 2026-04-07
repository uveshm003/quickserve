package com.quickserve.infrastructure.cache;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class CacheKeyConstantsTest {

    @Test
    void homepageKey_lowercasesCity() {
        assertThat(CacheKeyConstants.homepageKey("Bangalore")).isEqualTo("homepage:bangalore");
        assertThat(CacheKeyConstants.homepageKey("MUMBAI")).isEqualTo("homepage:mumbai");
    }

    @Test
    void offeringKey_formatsCorrectly() {
        assertThat(CacheKeyConstants.offeringKey("uuid-123")).isEqualTo("offering:uuid-123");
    }

    @Test
    void buildLockKey_lowercasesCity() {
        assertThat(CacheKeyConstants.buildLockKey("Delhi")).isEqualTo("build_lock:delhi");
    }

    @Test
    void subcatOfferingsKey_formatsCorrectly() {
        assertThat(CacheKeyConstants.subcatOfferingsKey("sub-abc")).isEqualTo("subcat:sub-abc:offerings");
    }

    @Test
    void sectionsKey_lowercasesCity() {
        assertThat(CacheKeyConstants.sectionsKey("Hyderabad")).isEqualTo("sections:hyderabad");
    }

    @Test
    void bannersKey_lowercasesCity() {
        assertThat(CacheKeyConstants.bannersKey("Chennai")).isEqualTo("banners:chennai");
    }
}
