enum UserRole { customer, driver, admin, dispatcher, support }

UserRole roleFromString(String? s) => UserRole.values.firstWhere(
      (r) => r.name == s,
      orElse: () => UserRole.customer,
    );

/// A person using DaweiDeli — mirrors the `profiles` table.
class UserProfile {
  final String id;
  final UserRole role;
  final String fullName;
  final String? email;
  final String? phone;
  final String? avatarUrl;
  final String locale;
  final double rating;
  final int ratingCount;
  final bool isActive;
  final bool isBlocked;

  const UserProfile({
    required this.id,
    required this.role,
    required this.fullName,
    this.email,
    this.phone,
    this.avatarUrl,
    this.locale = 'my',
    this.rating = 5.0,
    this.ratingCount = 0,
    this.isActive = true,
    this.isBlocked = false,
  });

  bool get needsPhone => phone == null || phone!.trim().isEmpty;

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        id: j['id'] as String,
        role: roleFromString(j['role'] as String?),
        fullName: (j['full_name'] ?? 'User') as String,
        email: j['email'] as String?,
        phone: j['phone'] as String?,
        avatarUrl: j['avatar_url'] as String?,
        locale: (j['locale'] ?? 'my') as String,
        rating: (j['rating'] as num?)?.toDouble() ?? 5.0,
        ratingCount: (j['rating_count'] as int?) ?? 0,
        isActive: (j['is_active'] as bool?) ?? true,
        isBlocked: (j['is_blocked'] as bool?) ?? false,
      );
}
