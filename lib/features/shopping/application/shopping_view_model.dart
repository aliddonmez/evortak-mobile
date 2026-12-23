import 'package:uuid/uuid.dart';

import '../../../core/application/record_view_model.dart';
import '../domain/shopping_item.dart';
import '../domain/shopping_rules.dart';

class ShoppingViewModel extends RecordViewModel<ShoppingItem> {
  ShoppingViewModel(super.repository, {this.actorId, this.memberNames});
  final String? actorId;
  final Map<String, String> Function()? memberNames;
  bool get isShared => actorId != null;
  Map<String, String> get members => Map.unmodifiable(
    memberNames?.call() ??
        (actorId == null ? <String, String>{} : {actorId!: 'Ev üyesi'}),
  );
  String memberLabel(String id) => members[id] ?? 'Eski ev üyesi';
  Future<bool> claim(String id) => _participate(id, release: false);
  Future<bool> release(String id) => _participate(id, release: true);
  Future<bool> _participate(String id, {required bool release}) => change((
    items,
  ) {
    if (!isShared) {
      throw const FormatException(
        'Üstlenme yalnız ortak listede kullanılabilir.',
      );
    }
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('Ürün artık mevcut değil.');
    items[index] = release
        ? ShoppingRules.release(items[index], actorId!, members.keys.toSet())
        : ShoppingRules.claim(items[index], actorId!, members.keys.toSet());
    return items;
  });

  List<ShoppingItem> get needed =>
      records.where((item) => !item.purchased).toList();
  List<ShoppingItem> get purchased =>
      records.where((item) => item.purchased).toList();

  Future<bool> saveItem({
    String? id,
    required String name,
    required String quantity,
    ShoppingItem? expected,
  }) => change((items) {
    final cleanName = name.trim();
    final cleanQuantity = quantity.trim();
    if (cleanName.isEmpty ||
        cleanName.length > 500 ||
        cleanQuantity.isEmpty ||
        cleanQuantity.length > 200) {
      throw const FormatException('Ürün adı ve miktar geçerli olmalı.');
    }
    if (id == null) {
      return [
        ...items,
        ShoppingItem(
          id: const Uuid().v4(),
          name: cleanName,
          quantity: cleanQuantity,
        ),
      ];
    }
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('Ürün artık mevcut değil.');
    if (expected != null &&
        !ShoppingRules.matchesEditor(items[index], expected)) {
      throw const FormatException(
        'Ürün sen düzenlerken değişti. Formu kapatıp güncel ürünü yeniden aç.',
      );
    }
    items[index] = ShoppingItem(
      id: id,
      name: cleanName,
      quantity: cleanQuantity,
      purchased: items[index].purchased,
      claimedBy: items[index].claimedBy,
    );
    return items;
  });

  Future<bool> setPurchased(String id, bool purchased) => change((items) {
    final index = items.indexWhere((item) => item.id == id);
    if (index < 0) throw const FormatException('Ürün artık mevcut değil.');
    final old = items[index];
    items[index] = ShoppingItem(
      id: old.id,
      name: old.name,
      quantity: old.quantity,
      purchased: purchased,
      claimedBy: purchased || old.purchased ? null : old.claimedBy,
    );
    return items;
  });

  Future<bool> delete(String id) =>
      change((items) => items.where((item) => item.id != id).toList());
}
