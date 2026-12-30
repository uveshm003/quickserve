import '../core/utils/json_utils.dart';

// ── Banner ────────────────────────────────────────────────────────────────────
class BannerItem {
  final String id;
  final String imageUrl;
  final String title;
  final String subtitle;
  final String ctaLabel;
  final String navigateType;
  final String navigateValue;
  final int displayOrder;

  BannerItem.fromJson(Map<String, dynamic> j)
    : id = asString(j['id']),
      imageUrl = asString(j['imageUrl']),
      title = asString(j['title']),
      subtitle = asString(j['subtitle']),
      ctaLabel = asString(j['ctaLabel'], 'Book Now'),
      navigateType = asString(j['navigateType']),
      navigateValue = asString(j['navigateValue']),
      displayOrder = asInt(j['displayOrder']);
}

// ── Offering (service card inside a section) ──────────────────────────────────
class Offering {
  final String offeringId;
  final String name;
  final String imageUrl;
  final int displayPrice;
  final double rating;
  final String bookingLabel;
  final String subcategoryId;

  Offering.fromJson(Map<String, dynamic> j)
    : offeringId = asString(j['offeringId']),
      name = asString(j['name']),
      imageUrl = asString(j['imageUrl']),
      displayPrice = asInt(j['displayPrice']),
      rating = asDouble(j['rating']),
      bookingLabel = asString(j['bookingLabel']),
      subcategoryId = asString(j['subcategoryId']);
}

// ── Section (e.g. "Most Booked") ──────────────────────────────────────────────
class HomeSection {
  final String id;
  final String title;
  final String subtitle;
  final int displayOrder;
  final List<Offering> offerings;

  HomeSection.fromJson(Map<String, dynamic> j)
    : id = asString(j['id']),
      title = asString(j['title']),
      subtitle = asString(j['subtitle']),
      displayOrder = asInt(j['displayOrder']),
      offerings = asListOf(j['offerings'], Offering.fromJson);
}

// ── Subcategory ───────────────────────────────────────────────────────────────
class Subcategory {
  final String id;
  final String name;
  final String imageUrl;
  final int sortOrder;

  Subcategory.fromJson(Map<String, dynamic> j)
    : id = asString(j['id']),
      name = asString(j['name']),
      imageUrl = asString(j['imageUrl']),
      sortOrder = asInt(j['sortOrder']);
}

// ── Category ──────────────────────────────────────────────────────────────────
class Category {
  final String id;
  final String name;
  final String imageUrl;
  final int sortOrder;
  final List<Subcategory> subcategories;

  Category.fromJson(Map<String, dynamic> j)
    : id = asString(j['id']),
      name = asString(j['name']),
      imageUrl = asString(j['imageUrl']),
      sortOrder = asInt(j['sortOrder']),
      subcategories = asListOf(j['subcategories'], Subcategory.fromJson);
}
