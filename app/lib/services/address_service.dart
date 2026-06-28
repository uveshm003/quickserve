import '../models/address_models.dart';

/// In-memory store of the user's saved addresses.
///
/// ⚠️ MOCK: seeded with sample data and not persisted (mirrors
/// `CartStateService`). When a real addresses endpoint exists, back these
/// methods with `ApiClient` calls — the screen only depends on this surface:
/// [all], [add], [remove], [setDefault].
class AddressService {
  static int _seq = 2;

  static final List<SavedAddress> _items = [
    const SavedAddress(
      id: 'addr_1',
      label: 'Home',
      line1: '12, Brigade Gardens',
      area: 'Marathahalli',
      city: 'Bangalore',
      pincode: '560001',
      isDefault: true,
    ),
    const SavedAddress(
      id: 'addr_2',
      label: 'Work',
      line1: 'Tech Park, Tower B',
      area: 'Whitefield',
      city: 'Bangalore',
      pincode: '560066',
    ),
  ];

  static List<SavedAddress> all() => List.unmodifiable(_items);

  static void add({
    required String label,
    required String line1,
    required String area,
    required String city,
    required String pincode,
  }) {
    final makeDefault = _items.isEmpty;
    _items.add(SavedAddress(
      id: 'addr_${++_seq}',
      label: label,
      line1: line1,
      area: area,
      city: city,
      pincode: pincode,
      isDefault: makeDefault,
    ));
  }

  static void remove(String id) {
    final wasDefault = _items.any((a) => a.id == id && a.isDefault);
    _items.removeWhere((a) => a.id == id);
    // Keep a default if any remain.
    if (wasDefault && _items.isNotEmpty && !_items.any((a) => a.isDefault)) {
      _items[0] = _items[0].copyWith(isDefault: true);
    }
  }

  static void setDefault(String id) {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isDefault: _items[i].id == id);
    }
  }
}
