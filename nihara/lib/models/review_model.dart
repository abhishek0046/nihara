/// Review data model.
class ReviewModel {
  final String id;
  final String userId;
  final String productId;
  final int rating;
  final String? reviewText;
  final bool isVerifiedPurchase;
  final DateTime createdAt;

  // Eager-loaded
  final String? reviewerName;
  final String? reviewerAvatar;

  const ReviewModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.rating,
    this.reviewText,
    required this.isVerifiedPurchase,
    required this.createdAt,
    this.reviewerName,
    this.reviewerAvatar,
  });

  factory ReviewModel.fromMap(Map<String, dynamic> map) {
    final profile = map['profiles'] as Map<String, dynamic>?;
    return ReviewModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      productId: map['product_id'] as String,
      rating: map['rating'] as int,
      reviewText: map['review_text'] as String?,
      isVerifiedPurchase: map['is_verified_purchase'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
      reviewerName: profile?['full_name'] as String?,
      reviewerAvatar: profile?['avatar_url'] as String?,
    );
  }
}
