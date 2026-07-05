/// Cart item — held entirely in-memory (provider state).
/// Persisted to Supabase only when an order is placed.
class CartItemModel {
  final String productId;
  final String variantId;
  final String productName;
  final String colorName;
  final String colorHex;
  final String size;
  final String imageUrl;
  final double unitPrice;
  int quantity;

  CartItemModel({
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.colorName,
    required this.colorHex,
    required this.size,
    required this.imageUrl,
    required this.unitPrice,
    required this.quantity,
  });

  double get lineTotal => unitPrice * quantity;

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      productId: productId,
      variantId: variantId,
      productName: productName,
      colorName: colorName,
      colorHex: colorHex,
      size: size,
      imageUrl: imageUrl,
      unitPrice: unitPrice,
      quantity: quantity ?? this.quantity,
    );
  }

  // Unique key combining variant
  String get key => '$productId-$variantId';
}
