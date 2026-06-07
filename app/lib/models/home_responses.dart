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
      : id = j['id'],
        imageUrl = j['imageUrl'],
        title = j['title'],
        subtitle = j['subtitle'],
        ctaLabel = j['ctaLabel'],
        navigateType = j['navigateType'],
        navigateValue = j['navigateValue'],
        displayOrder = j['displayOrder'];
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
      : offeringId = j['offeringId'],
        name = j['name'],
        imageUrl = j['imageUrl'],
        displayPrice = j['displayPrice'],
        rating = (j['rating'] as num).toDouble(),
        bookingLabel = j['bookingLabel'],
        subcategoryId = j['subcategoryId'];
}

// ── Section (e.g. "Most Booked") ──────────────────────────────────────────────
class HomeSection {
  final String id;
  final String title;
  final String subtitle;
  final int displayOrder;
  final List<Offering> offerings;

  HomeSection.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        title = j['title'],
        subtitle = j['subtitle'],
        displayOrder = j['displayOrder'],
        offerings = (j['offerings'] as List)
            .map((o) => Offering.fromJson(o))
            .toList();
}

// ── Subcategory ───────────────────────────────────────────────────────────────
class Subcategory {
  final String id;
  final String name;
  final String imageUrl;
  final int sortOrder;

  Subcategory.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        name = j['name'],
        imageUrl = j['imageUrl'],
        sortOrder = j['sortOrder'] ?? 0;
}

// ── Category ──────────────────────────────────────────────────────────────────
class Category {
  final String id;
  final String name;
  final String imageUrl;
  final int sortOrder;
  final List<Subcategory> subcategories;

  Category.fromJson(Map<String, dynamic> j)
      : id = j['id'],
        name = j['name'],
        imageUrl = j['imageUrl'],
        sortOrder = j['sortOrder'] ?? 0,
        subcategories = (j['subcategories'] as List? ?? [])
            .map((s) => Subcategory.fromJson(s))
            .toList();
}
