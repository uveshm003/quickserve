class MenuResponse {
  final String subcategoryId;
  final List<MenuOffering> offerings;

  MenuResponse({
    required this.subcategoryId,
    required this.offerings,
  });

  factory MenuResponse.fromJson(Map<String, dynamic> json) {
    return MenuResponse(
      subcategoryId: json['subcategoryId'] ?? '',
      offerings: (json['offerings'] as List? ?? [])
          .map((e) => MenuOffering.fromJson(e))
          .toList(),
    );
  }
}

class MenuOffering {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double rating;
  final int bookingCount;
  final String bookingLabel;
  final List<ExtraOption> extras;
  final OfferingContent offeringContent;

  MenuOffering({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.rating,
    required this.bookingCount,
    required this.bookingLabel,
    required this.extras,
    required this.offeringContent,
  });

  factory MenuOffering.fromJson(Map<String, dynamic> json) {
    return MenuOffering(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      bookingCount: (json['bookingCount'] as num?)?.toInt() ?? 0,
      bookingLabel: json['bookingLabel'] ?? '',
      extras: (json['extras'] as List? ?? [])
          .map((e) => ExtraOption.fromJson(e))
          .toList(),
      offeringContent: OfferingContent.fromJson(
        json['offeringContent'] ?? {
          'sections': [],
        },
      ),
    );
  }
}

class ExtraOption {
  final String label;
  final String priceId;
  final int price;
  final int duration;

  ExtraOption({
    required this.label,
    required this.priceId,
    required this.price,
    required this.duration,
  });

  factory ExtraOption.fromJson(Map<String, dynamic> json) {
    return ExtraOption(
      label: json['label'] ?? '',
      priceId: json['priceId'] ?? '',
      price: (json['price'] as num?)?.toInt() ?? 0,
      duration: (json['duration'] as num?)?.toInt() ?? 0,
    );
  }
}

class OfferingContent {
  final List<ContentSection> sections;

  OfferingContent({
    required this.sections,
  });

  factory OfferingContent.fromJson(Map<String, dynamic> json) {
    return OfferingContent(
      sections: (json['sections'] as List? ?? [])
          .map((e) => ContentSection.fromJson(e))
          .toList(),
    );
  }
}

class ContentSection {
  final String type;
  final String title;
  final dynamic items;
  final String? disclaimer;

  ContentSection({
    required this.type,
    required this.title,
    required this.items,
    this.disclaimer,
  });

  factory ContentSection.fromJson(Map<String, dynamic> json) {
    return ContentSection(
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      items: json['items'],
      disclaimer: json['disclaimer'],
    );
  }
}