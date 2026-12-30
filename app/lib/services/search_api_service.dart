import '../models/home_responses.dart';
import 'home_api_service.dart';
import 'location_service.dart';

/// One line in the search results. Opens the menu of [subcategoryId].
class SearchResult {
  final String name;
  final String subcategoryId;

  /// The service itself, or null when the match is a whole subcategory.
  final Offering? offering;

  /// The category a subcategory belongs to.
  final String category;

  const SearchResult({required this.name, required this.subcategoryId, this.offering, this.category = ''});
}

/// There is no search endpoint yet, so this looks through the services on the homepage for the
/// current area: every subcategory, and the offerings in its sections.
class SearchApiService {
  static Future<List<SearchResult>> search(String query) async {
    final words = query.trim().toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return const [];

    final loaded = HomeApiService.latest;
    final page = loaded != null && loaded.pincode == LocationService.pincode ? loaded : await HomeApiService.fetchHomepage();
    bool matches(String text) => words.every(text.toLowerCase().contains);

    final seen = <String>{};
    return [
      for (final section in page.sections)
        for (final offering in section.offerings)
          if (offering.subcategoryId.isNotEmpty && matches(offering.name) && seen.add(offering.offeringId))
            SearchResult(name: offering.name, subcategoryId: offering.subcategoryId, offering: offering),
      for (final category in page.categories)
        for (final sub in category.subcategories)
          if (sub.id.isNotEmpty && matches('${category.name} ${sub.name}') && seen.add('sub:${sub.id}'))
            SearchResult(name: sub.name, subcategoryId: sub.id, category: category.name),
    ];
  }
}
