class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.name,
    required this.quantity,
    this.purchased = false,
    this.claimedBy,
  });

  final String id;
  final String name;
  final String quantity;
  final bool purchased;
  final String? claimedBy;
  ShoppingItem withClaim(String? id) => ShoppingItem(
    id: this.id,
    name: name,
    quantity: quantity,
    purchased: purchased,
    claimedBy: id,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'purchased': purchased,
  };

  factory ShoppingItem.fromJson(Map<String, dynamic> json) => ShoppingItem(
    id: json['id'] as String,
    name: json['name'] as String,
    quantity: json['quantity'] as String,
    purchased: json['purchased'] as bool,
  );
}
