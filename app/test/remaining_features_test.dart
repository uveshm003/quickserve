import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:quick_serve_flutter/models/address_models.dart';
import 'package:quick_serve_flutter/models/location_models.dart';
import 'package:quick_serve_flutter/services/address_service.dart';
import 'package:quick_serve_flutter/services/location_api_service.dart';
import 'package:quick_serve_flutter/services/location_service.dart';
import 'package:quick_serve_flutter/services/saved_payment_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ServiceableLocation', () {
    test('fromJson + key', () {
      final l = ServiceableLocation.fromJson(
          const {'city': 'Pune', 'area': 'Kothrud', 'pincode': '411038'});
      expect(l.city, 'Pune');
      expect(l.key, 'Pune|Kothrud|411038');
    });

    test('mock service returns serviceable areas', () async {
      final list = await LocationApiService.fetchServiceableLocations();
      expect(list, isNotEmpty);
      expect(list.any((l) => l.city == 'Bangalore'), isTrue);
    });
  });

  group('LocationService', () {
    setUp(() => FlutterSecureStorage.setMockInitialValues({}));

    test('defaults to Bangalore before any selection', () {
      expect(LocationService.city, 'Bangalore');
      expect(LocationService.pincode, '560001');
    });

    test('setLocation updates the in-memory cache', () async {
      await LocationService.setLocation(
          city: 'Mumbai', area: 'Bandra', pincode: '400050');
      expect(LocationService.city, 'Mumbai');
      expect(LocationService.area, 'Bandra');
      expect(LocationService.pincode, '400050');
    });
  });

  group('SavedAddress + AddressService', () {
    test('fromJson safe defaults', () {
      final a = SavedAddress.fromJson(const {});
      expect(a.label, '');
      expect(a.isDefault, isFalse);
    });

    test('seeded list, add, set-default and remove behaviour', () {
      // Seeded with 2; first is default.
      expect(AddressService.all().length, 2);
      expect(AddressService.all().first.isDefault, isTrue);

      AddressService.add(
        label: 'Other',
        line1: '5 Lake View',
        area: 'Indiranagar',
        city: 'Bangalore',
        pincode: '560038',
      );
      expect(AddressService.all().length, 3);
      final added = AddressService.all().last;
      expect(added.isDefault, isFalse); // not default when others exist

      AddressService.setDefault(added.id);
      expect(AddressService.all().firstWhere((a) => a.id == added.id).isDefault,
          isTrue);
      expect(AddressService.all().where((a) => a.isDefault).length, 1);

      // Removing the default reassigns a default to a remaining address.
      AddressService.remove(added.id);
      expect(AddressService.all().length, 2);
      expect(AddressService.all().where((a) => a.isDefault).length, 1);
    });
  });

  group('SavedPaymentService', () {
    test('returns mock methods with one default', () async {
      final list = await SavedPaymentService.fetchMethods();
      expect(list, isNotEmpty);
      expect(list.where((m) => m.isDefault).length, 1);
    });
  });
}
