import '../core/network/api_client.dart';
import '../core/utils/json_utils.dart';
import '../models/home_responses.dart';
import 'location_service.dart';

class HomeApiService {
  /// The last homepage loaded, which search looks through.
  static Homepage? latest;

  // GET /homepage?city=&pincode=  (auth required)
  // Uses the area picked in LocationService.
  static Future<Homepage> fetchHomepage() async {
    final pincode = LocationService.pincode;
    final res = await ApiClient.instance.get('/homepage', query: {'city': LocationService.city, 'pincode': pincode});
    final page = Homepage.fromJson(res.unwrapData(fallback: 'Could not load services'), pincode: pincode);
    // A slow answer for the previous area must not replace the current one.
    if (pincode == LocationService.pincode) latest = page;
    return page;
  }
}

class Homepage {
  final String pincode;
  final List<BannerItem> banners;
  final List<Category> categories;
  final List<HomeSection> sections;

  const Homepage({required this.pincode, this.banners = const [], this.categories = const [], this.sections = const []});

  factory Homepage.fromJson(Json json, {required String pincode}) => Homepage(
    pincode: pincode,
    banners: asListOf(json['banners'], BannerItem.fromJson)..sort((a, b) => a.displayOrder.compareTo(b.displayOrder)),
    categories: asListOf(json['categories'], Category.fromJson)..sort((a, b) => a.sortOrder.compareTo(b.sortOrder)),
    sections: asListOf(json['sections'], HomeSection.fromJson)..sort((a, b) => a.displayOrder.compareTo(b.displayOrder)),
  );

  bool get isEmpty => banners.isEmpty && categories.isEmpty && sections.isEmpty;
}
