/// Banner data model.
class BannerModel {
  final String id;
  final String imageUrl;
  final String? title;
  final String? subtitle;
  final String linkType; // category | product | url | none
  final String? linkTarget;
  final bool isActive;
  final int displayOrder;

  const BannerModel({
    required this.id,
    required this.imageUrl,
    this.title,
    this.subtitle,
    required this.linkType,
    this.linkTarget,
    required this.isActive,
    required this.displayOrder,
  });

  factory BannerModel.fromMap(Map<String, dynamic> map) {
    return BannerModel(
      id: map['id'] as String,
      imageUrl: map['image_url'] as String,
      title: map['title'] as String?,
      subtitle: map['subtitle'] as String?,
      linkType: map['link_type'] as String? ?? 'none',
      linkTarget: map['link_target'] as String?,
      isActive: map['is_active'] as bool? ?? false,
      displayOrder: map['display_order'] as int? ?? 0,
    );
  }
}
