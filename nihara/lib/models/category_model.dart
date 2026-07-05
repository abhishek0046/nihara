/// Category data model.
class CategoryModel {
  final String id;
  final String name;
  final String slug;
  final String? imageUrl;
  final String? parentId;
  final int displayOrder;
  final DateTime createdAt;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    this.imageUrl,
    this.parentId,
    this.displayOrder = 0,
    required this.createdAt,
  });

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      name: map['name'] as String,
      slug: map['slug'] as String,
      imageUrl: map['image_url'] as String?,
      parentId: map['parent_id'] as String?,
      displayOrder: map['display_order'] as int? ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  bool get isTopLevel => parentId == null;
}
