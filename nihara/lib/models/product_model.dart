// Product-related data models for Nihara.

class ProductModel {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? categoryId;
  final double basePrice;
  final double? compareAtPrice;
  final double taxRate;
  final String status; // draft | active | archived
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Eager-loaded relations
  final List<ProductImageModel> images;
  final List<ProductVariantModel> variants;
  final double? averageRating;
  final int? reviewCount;

  const ProductModel({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.categoryId,
    required this.basePrice,
    this.compareAtPrice,
    this.taxRate = 0,
    required this.status,
    required this.tags,
    required this.createdAt,
    required this.updatedAt,
    this.images = const [],
    this.variants = const [],
    this.averageRating,
    this.reviewCount,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as String,
      name: map['name'] as String,
      slug: map['slug'] as String,
      description: map['description'] as String?,
      categoryId: map['category_id'] as String?,
      basePrice: (map['base_price'] as num).toDouble(),
      compareAtPrice: map['compare_at_price'] != null
          ? (map['compare_at_price'] as num).toDouble()
          : null,
      taxRate: (map['tax_rate'] as num?)?.toDouble() ?? 0,
      status: map['status'] as String,
      tags: (map['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      images: (map['product_images'] as List<dynamic>?)
              ?.map((e) => ProductImageModel.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      variants: (map['product_variants'] as List<dynamic>?)
              ?.map((e) => ProductVariantModel.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      averageRating: map['average_rating'] != null
          ? (map['average_rating'] as num).toDouble()
          : null,
      reviewCount: map['review_count'] as int?,
    );
  }

  String get primaryImageUrl =>
      images.isNotEmpty ? images.first.imageUrl : '';

  bool get hasDiscount =>
      compareAtPrice != null && compareAtPrice! > basePrice;

  double get discountPercent {
    if (!hasDiscount) return 0;
    return ((compareAtPrice! - basePrice) / compareAtPrice! * 100)
        .roundToDouble();
  }

  bool get isAvailable =>
      variants.any((v) => v.isAvailable && v.stockQuantity > 0);

  List<String> get availableSizes => variants
      .where((v) => v.isAvailable && v.stockQuantity > 0)
      .map((v) => v.size)
      .toSet()
      .toList();

  List<ProductVariantModel> get availableColors {
    final seen = <String>{};
    return variants
        .where((v) => seen.add(v.colorName))
        .toList();
  }

  ProductModel copyWith({List<ProductVariantModel>? variants}) {
    return ProductModel(
      id: id,
      name: name,
      slug: slug,
      description: description,
      categoryId: categoryId,
      basePrice: basePrice,
      compareAtPrice: compareAtPrice,
      taxRate: taxRate,
      status: status,
      tags: tags,
      createdAt: createdAt,
      updatedAt: updatedAt,
      images: images,
      variants: variants ?? this.variants,
      averageRating: averageRating,
      reviewCount: reviewCount,
    );
  }
}

class ProductImageModel {
  final String id;
  final String productId;
  final String imageUrl;
  final int displayOrder;

  const ProductImageModel({
    required this.id,
    required this.productId,
    required this.imageUrl,
    required this.displayOrder,
  });

  factory ProductImageModel.fromMap(Map<String, dynamic> map) {
    return ProductImageModel(
      id: map['id'] as String,
      productId: map['product_id'] as String,
      imageUrl: map['image_url'] as String,
      displayOrder: map['display_order'] as int? ?? 0,
    );
  }
}

class ProductVariantModel {
  final String id;
  final String productId;
  final String colorName;
  final String colorHex;
  final String size;
  final String sku;
  final int stockQuantity;
  final bool isAvailable;
  final String? variantImageUrl;

  const ProductVariantModel({
    required this.id,
    required this.productId,
    required this.colorName,
    required this.colorHex,
    required this.size,
    required this.sku,
    required this.stockQuantity,
    required this.isAvailable,
    this.variantImageUrl,
  });

  factory ProductVariantModel.fromMap(Map<String, dynamic> map) {
    return ProductVariantModel(
      id: map['id'] as String,
      productId: map['product_id'] as String,
      colorName: map['color_name'] as String,
      colorHex: map['color_hex'] as String? ?? '#000000',
      size: map['size'] as String,
      sku: map['sku'] as String,
      stockQuantity: map['stock_quantity'] as int? ?? 0,
      isAvailable: map['is_available'] as bool? ?? true,
      variantImageUrl: map['variant_image_url'] as String?,
    );
  }

  bool get inStock => isAvailable && stockQuantity > 0;
}
