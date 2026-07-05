class OrderItemModel {
  final String id;
  final String orderId;
  final String productId;
  final String variantId;
  final String productName;
  final String colorName;
  final String size;
  final int quantity;
  final double unitPrice;
  final double lineTotal;
  final String? imageUrl;
  final DateTime createdAt;

  const OrderItemModel({
    required this.id,
    required this.orderId,
    required this.productId,
    required this.variantId,
    required this.productName,
    required this.colorName,
    required this.size,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
    this.imageUrl,
    required this.createdAt,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      productId: json['product_id'] as String,
      variantId: json['variant_id'] as String,
      productName: json['product_name'] as String,
      colorName: json['color_name'] as String,
      size: json['size'] as String,
      quantity: json['quantity'] is int
          ? json['quantity'] as int
          : int.parse(json['quantity'].toString()),
      unitPrice: num.parse(json['unit_price'].toString()).toDouble(),
      lineTotal: num.parse(json['line_total'].toString()).toDouble(),
      imageUrl: json['image_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
