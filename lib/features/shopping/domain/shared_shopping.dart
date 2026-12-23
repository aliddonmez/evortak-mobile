import 'shopping_item.dart';

// P-EV-17.1: a collection revision protects the whole atomic mutation.
class SharedShoppingBatch {
  SharedShoppingBatch({
    required this.revision,
    required List<ShoppingItem> items,
  }) : items = List.unmodifiable(items) {
    if (revision < 0) throw const FormatException('Geçersiz liste sürümü.');
    final ids = <String>{};
    for (final item in items) {
      if (item.id == '_state' ||
          item.id.isEmpty ||
          item.id.length > 1500 ||
          item.id.contains('/') ||
          !ids.add(item.id) ||
          item.name.trim() != item.name ||
          item.name.isEmpty ||
          item.name.length > 500 ||
          item.quantity.trim() != item.quantity ||
          item.quantity.isEmpty ||
          item.quantity.length > 200 ||
          (item.claimedBy != null &&
              (item.purchased ||
                  item.claimedBy!.isEmpty ||
                  item.claimedBy!.length > 1500 ||
                  item.claimedBy!.contains('/')))) {
        throw const FormatException('Ortak liste kaydı geçersiz. Yenile.');
      }
    }
  }
  final int revision;
  final List<ShoppingItem> items;

  Map<String, ShoppingItem> get byId => {
    for (final item in items) item.id: item,
  };
  SharedShoppingBatch next(List<ShoppingItem> records) =>
      SharedShoppingBatch(revision: revision + 1, items: records);
  static bool same(ShoppingItem a, ShoppingItem b) =>
      a.id == b.id &&
      a.name == b.name &&
      a.quantity == b.quantity &&
      a.purchased == b.purchased &&
      a.claimedBy == b.claimedBy;
}
