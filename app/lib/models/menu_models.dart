import '../core/utils/json_utils.dart';

class MenuResponse {
  final String subcategoryId;
  final List<MenuOffering> offerings;

  MenuResponse({required this.subcategoryId, required this.offerings});

  factory MenuResponse.fromJson(Map<String, dynamic> json) {
    return MenuResponse(subcategoryId: asString(json['subcategoryId']), offerings: asListOf(json['offerings'], MenuOffering.fromJson));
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
      id: asString(json['id']),
      name: asString(json['name']),
      description: asString(json['description']),
      imageUrl: asString(json['imageUrl']),
      rating: asDouble(json['rating']),
      bookingCount: asInt(json['bookingCount']),
      bookingLabel: asString(json['bookingLabel']),
      extras: asListOf(json['extras'], ExtraOption.fromJson),
      offeringContent: OfferingContent.fromJson(asJson(json['offeringContent'])),
    );
  }
}

class ExtraOption {
  final String label;
  final String priceId;
  final int price;
  final int duration;

  ExtraOption({required this.label, required this.priceId, required this.price, required this.duration});

  factory ExtraOption.fromJson(Map<String, dynamic> json) {
    return ExtraOption(
      label: asString(json['label']),
      priceId: asString(json['priceId']),
      price: asInt(json['price']),
      duration: asInt(json['duration']),
    );
  }
}

class OfferingContent {
  final List<ContentSection> sections;

  OfferingContent({required this.sections});

  factory OfferingContent.fromJson(Map<String, dynamic> json) {
    return OfferingContent(sections: asListOf(json['sections'], ContentSection.fromJson));
  }
}

class ContentSection {
  final String type;
  final String title;
  final dynamic items;
  final String disclaimer;

  ContentSection({required this.type, required this.title, required this.items, this.disclaimer = ''});

  factory ContentSection.fromJson(Map<String, dynamic> json) {
    return ContentSection(
      type: asString(json['type']),
      title: asString(json['title']),
      items: json['items'],
      disclaimer: asString(json['disclaimer']),
    );
  }
}
