import '../models/cart_models.dart';
import '../models/menu_models.dart';

class CartStateService {
  static final List<CartItem> items = [];

  static String? currentSubcategoryId;

  static CartSummary? summary;

  static bool hasItems() {
    return items.isNotEmpty;
  }

  static int itemCount() {
    return items.fold(0, (sum, item) => sum + item.quantity);
  }

  /// Menu prices, before tax. The server's own total replaces it in the cart.
  static int subtotal() => items.fold(0, (sum, item) => sum + item.unitPrice * item.quantity);

  /// How many of an offering are in the cart, across its packages.
  static int countOf(String offeringId) => items.where((i) => i.offeringId == offeringId).fold(0, (sum, i) => sum + i.quantity);

  static void clearCart() {
    items.clear();
    summary = null;
    currentSubcategoryId = null;
  }

  static bool canAddToSubcategory(String subcategoryId) {
    return currentSubcategoryId == null || currentSubcategoryId == subcategoryId;
  }

  static int getQuantity(String offeringId, String extraId) {
    final index = items.indexWhere((item) => item.offeringId == offeringId && item.extraId == extraId);

    if (index == -1) {
      return 0;
    }

    return items[index].quantity;
  }

  static void addItem(MenuOffering offering, ExtraOption extra, String subcategoryId) {
    currentSubcategoryId = subcategoryId;

    final index = items.indexWhere((item) => item.offeringId == offering.id && item.extraId == extra.priceId);

    if (index >= 0) {
      items[index].quantity++;
      return;
    }

    items.add(
      CartItem(
        offeringId: offering.id,
        offeringName: offering.name,
        offeringExtraLabel: extra.label,
        extraId: extra.priceId,
        unitPrice: extra.price,
        quantity: 1,
      ),
    );
  }

  static void increaseQuantity(String offeringId, String extraId) {
    final index = items.indexWhere((item) => item.offeringId == offeringId && item.extraId == extraId);

    if (index == -1) {
      return;
    }

    items[index].quantity++;
  }

  static void decreaseQuantity(String offeringId, String extraId) {
    final index = items.indexWhere((item) => item.offeringId == offeringId && item.extraId == extraId);

    if (index == -1) {
      return;
    }

    if (items[index].quantity > 1) {
      items[index].quantity--;
    } else {
      items.removeAt(index);
    }

    if (items.isEmpty) {
      currentSubcategoryId = null;
      summary = null;
    }
  }

  static void deleteItem(String offeringId, String extraId) {
    items.removeWhere((item) => item.offeringId == offeringId && item.extraId == extraId);

    if (items.isEmpty) {
      currentSubcategoryId = null;
      summary = null;
    }
  }
}
