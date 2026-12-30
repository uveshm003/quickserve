import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/constants/api_constants.dart';

/// Holds the user's currently selected service location and persists it.
///
/// Provides **synchronous** getters (`city`/`pincode`/`area`) backed by an
/// in-memory cache so API services can read it without awaiting. Call [load]
/// once at startup (see `main`) to hydrate the cache from secure storage;
/// [setLocation] updates the cache and persists the change.
///
/// Defaults to the original hardcoded values in [LocationConfig] when nothing
/// has been chosen yet.
class LocationService {
  static const _storage = FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: true));
  static const _cityKey = 'loc_city';
  static const _areaKey = 'loc_area';
  static const _pincodeKey = 'loc_pincode';

  static String city = LocationConfig.city;
  static String area = LocationConfig.area;
  static String pincode = LocationConfig.pincode;

  /// Hydrate the in-memory cache from storage. Safe to call once at startup;
  /// falls back to the [LocationConfig] defaults on any read failure.
  static Future<void> load() async {
    try {
      final c = await _storage.read(key: _cityKey);
      final a = await _storage.read(key: _areaKey);
      final p = await _storage.read(key: _pincodeKey);
      if (c != null && c.isNotEmpty) city = c;
      if (a != null && a.isNotEmpty) area = a;
      if (p != null && p.isNotEmpty) pincode = p;
    } catch (_) {
      // Keep defaults if storage is unavailable.
    }
  }

  static Future<void> setLocation({required String city, required String area, required String pincode}) async {
    LocationService.city = city;
    LocationService.area = area;
    LocationService.pincode = pincode;
    try {
      await _storage.write(key: _cityKey, value: city);
      await _storage.write(key: _areaKey, value: area);
      await _storage.write(key: _pincodeKey, value: pincode);
    } catch (_) {
      // The choice still holds until the app closes.
    }
  }
}
