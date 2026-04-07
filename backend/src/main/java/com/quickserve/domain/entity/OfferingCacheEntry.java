package com.quickserve.domain.entity;

import com.fasterxml.jackson.annotation.JsonCreator;
import com.fasterxml.jackson.annotation.JsonProperty;

import java.math.BigDecimal;

/**
 * Cache-shape entity for a single offering stored at offering:{id}.
 *
 * is_visible is pre-resolved at cache build time:
 *   offering ACTIVE AND subcategory ACTIVE AND category ACTIVE
 * This avoids any DB/status traversal at request time.
 *
 * Jackson annotations are required because this object is serialized to Redis as JSON
 * and deserialized back. All-args constructor + @JsonCreator is the immutable-safe pattern.
 */
public class OfferingCacheEntry {

    private final String id;
    private final String name;
    private final String imageUrl;
    private final BigDecimal startingPrice;
    private final BigDecimal ratingAvg;
    private final String bookingLabel;
    private final boolean visible;
    private final String subCategoryId;
    private final String categoryId;
    private final String subcategoryStatus;
    private final String categoryStatus;

    @JsonCreator
    public OfferingCacheEntry(
            @JsonProperty("id")                String id,
            @JsonProperty("name")              String name,
            @JsonProperty("imageUrl")          String imageUrl,
            @JsonProperty("startingPrice")     BigDecimal startingPrice,
            @JsonProperty("ratingAvg")         BigDecimal ratingAvg,
            @JsonProperty("bookingLabel")      String bookingLabel,
            @JsonProperty("visible")           boolean visible,
            @JsonProperty("subCategoryId")     String subCategoryId,
            @JsonProperty("categoryId")        String categoryId,
            @JsonProperty("subcategoryStatus") String subcategoryStatus,
            @JsonProperty("categoryStatus")    String categoryStatus) {
        this.id = id;
        this.name = name;
        this.imageUrl = imageUrl;
        this.startingPrice = startingPrice;
        this.ratingAvg = ratingAvg;
        this.bookingLabel = bookingLabel;
        this.visible = visible;
        this.subCategoryId = subCategoryId;
        this.categoryId = categoryId;
        this.subcategoryStatus = subcategoryStatus;
        this.categoryStatus = categoryStatus;
    }

    public String getId() { return id; }
    public String getName() { return name; }
    public String getImageUrl() { return imageUrl; }
    public BigDecimal getStartingPrice() { return startingPrice; }
    public BigDecimal getRatingAvg() { return ratingAvg; }
    public String getBookingLabel() { return bookingLabel; }
    public boolean isVisible() { return visible; }
    public String getSubCategoryId() { return subCategoryId; }
    public String getCategoryId() { return categoryId; }
    public String getSubcategoryStatus() { return subcategoryStatus; }
    public String getCategoryStatus() { return categoryStatus; }
}
