class CartItem {
  final String productId;
  final String name;
  final int quantity;
  final double price;

  const CartItem({
    required this.productId,
    required this.name,
    required this.quantity,
    required this.price,
  });

  /// Calculate total price for this item (price * quantity)
  double get totalPrice => price * quantity;

  /// Create a copy of CartItem with some fields replaced
  CartItem copyWith({
    String? productId,
    String? name,
    int? quantity,
    double? price,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
    );
  }
}
