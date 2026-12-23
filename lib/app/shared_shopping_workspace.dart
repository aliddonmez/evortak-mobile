import '../features/shopping/application/shopping_view_model.dart';
import '../features/shopping/domain/shopping_item.dart';
import 'household_record_workspace.dart';

// P-EV-18.4: preserve the EV-17 shopping composition and typed public API.
class SharedShoppingWorkspace
    extends HouseholdRecordWorkspace<ShoppingItem, ShoppingViewModel> {
  SharedShoppingWorkspace(super.account, super.households, super.factory);
}
