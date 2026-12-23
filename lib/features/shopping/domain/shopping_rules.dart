import 'shopping_item.dart';

// P-EV-26.1: participation is independent of purchasing an item.
class ShoppingRules {
  static ShoppingItem claim(
    ShoppingItem item,
    String actor,
    Set<String> members,
  ) {
    if (item.purchased ||
        !members.contains(actor) ||
        (item.claimedBy != null && item.claimedBy != actor)) {
      throw const FormatException('Bu ürün şu anda üstlenilemez.');
    }
    return item.withClaim(actor);
  }

  static ShoppingItem release(
    ShoppingItem item,
    String actor,
    Set<String> members,
  ) {
    if (item.purchased || !members.contains(actor) || item.claimedBy != actor) {
      throw const FormatException('Yalnız kendi üstlenmeni bırakabilirsin.');
    }
    return item.withClaim(null);
  }

  static bool matchesEditor(ShoppingItem current, ShoppingItem expected) =>
      current.id == expected.id &&
      current.name == expected.name &&
      current.quantity == expected.quantity &&
      current.purchased == expected.purchased &&
      current.claimedBy == expected.claimedBy;
}
