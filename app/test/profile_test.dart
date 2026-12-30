import 'package:flutter_test/flutter_test.dart';

import 'package:quick_serve_flutter/models/profile_models.dart';
import 'package:quick_serve_flutter/services/profile_api_service.dart';

void main() {
  group('UserProfile.fromJson', () {
    test('maps all fields', () {
      final p = UserProfile.fromJson(const {
        'id': 'u1',
        'name': 'Aarav Sharma',
        'mobileNumber': '+91 98765 43210',
        'email': 'a@b.com',
        'mobileVerified': true,
        'memberSince': '2025-01-12',
      });
      expect(p.id, 'u1');
      expect(p.name, 'Aarav Sharma');
      expect(p.mobileVerified, isTrue);
    });

    test('defaults are safe on empty/partial json', () {
      final p = UserProfile.fromJson(const {});
      expect(p.name, '');
      expect(p.mobileVerified, isFalse);
      expect(p.email, '');
    });
  });

  test('ProfileApiService returns a populated mock profile', () async {
    final p = await ProfileApiService.fetchProfile();
    expect(p.id, isNotEmpty);
    expect(p.name, isNotEmpty);
    expect(p.mobileVerified, isTrue);
  });
}
