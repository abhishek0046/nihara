/// User profile model — extends Supabase auth.users.
class ProfileModel {
  final String id;
  final String? fullName;
  final String? phone;
  final String? avatarUrl;
  final String role; // customer | admin
  final bool isBanned;
  final DateTime createdAt;

  const ProfileModel({
    required this.id,
    this.fullName,
    this.phone,
    this.avatarUrl,
    required this.role,
    required this.isBanned,
    required this.createdAt,
  });

  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      id: map['id'] as String,
      fullName: map['full_name'] as String?,
      phone: map['phone'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      role: map['role'] as String? ?? 'customer',
      isBanned: map['is_banned'] as bool? ?? false,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  bool get isAdmin => role == 'admin';

  String get displayName => fullName ?? 'Nihara User';
}
