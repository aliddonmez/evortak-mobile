import '../../household/data/firestore_record_repository.dart';
import '../../household/data/firestore_household_context.dart';
import '../domain/shared_shopping.dart';
import '../domain/shopping_item.dart';

// P-EV-18.2: retain EV-17's exact wire schema and public repository entry point.
class FirestoreShoppingRepository
    extends FirestoreRecordRepository<ShoppingItem> {
  FirestoreShoppingRepository(FirestoreHouseholdContext context, String homeId)
    : super(context, homeId, 'shopping', SharedShoppingCodec());
}

class SharedShoppingCodec extends FirestoreRecordCodec<ShoppingItem> {
  @override
  Set<String> get fields => {
    'id',
    'name',
    'quantity',
    'purchased',
    'claimedBy',
  };
  @override
  Set<String> get requiredFields => fields.difference({'claimedBy'});
  @override
  String id(ShoppingItem record) => record.id;
  @override
  ShoppingItem decode(Map<String, dynamic> data, {required bool pending}) =>
      ShoppingItem(
        id: data['id'] as String,
        name: data['name'] as String,
        quantity: data['quantity'] as String,
        purchased: data['purchased'] as bool,
        claimedBy: data['claimedBy'] as String?,
      );
  @override
  Map<String, dynamic> encode(ShoppingItem record) => {
    ...record.toJson(),
    'claimedBy': record.claimedBy,
  };
  @override
  void validate(List<ShoppingItem> records) {
    SharedShoppingBatch(revision: 0, items: records);
  }
}
