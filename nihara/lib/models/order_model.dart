import 'order_item_model.dart';
import 'address_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final AddressModel addressSnapshot;
  final double subtotal;
  final double discount;
  final double deliveryFee;
  final double total;
  final String paymentMethod;
  final String paymentStatus;
  final String? razorpayOrderId;
  final String? razorpayPaymentId;
  final String status;
  final String? promoCodeId;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Optional eagerly loaded relations
  final List<OrderItemModel>? items;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.addressSnapshot,
    required this.subtotal,
    required this.discount,
    required this.deliveryFee,
    required this.total,
    required this.paymentMethod,
    required this.paymentStatus,
    this.razorpayOrderId,
    this.razorpayPaymentId,
    required this.status,
    this.promoCodeId,
    required this.createdAt,
    required this.updatedAt,
    this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      addressSnapshot: AddressModel.fromJson(
        json['address_snapshot'] is Map<String, dynamic>
            ? json['address_snapshot'] as Map<String, dynamic>
            : (json['address_snapshot'] as Map).cast<String, dynamic>(),
      ),
      subtotal: num.parse(json['subtotal'].toString()).toDouble(),
      discount: num.parse(json['discount'].toString()).toDouble(),
      deliveryFee: num.parse(json['delivery_fee'].toString()).toDouble(),
      total: num.parse(json['total'].toString()).toDouble(),
      paymentMethod: json['payment_method'] as String,
      paymentStatus: json['payment_status'] as String,
      razorpayOrderId: json['razorpay_order_id'] as String?,
      razorpayPaymentId: json['razorpay_payment_id'] as String?,
      status: json['status'] as String,
      promoCodeId: json['promo_code_id'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      items: json['order_items'] != null
          ? (json['order_items'] as List).map((i) => OrderItemModel.fromJson(i as Map<String, dynamic>)).toList()
          : null,
    );
  }
}
