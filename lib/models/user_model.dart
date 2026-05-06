class UserModel {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String role; // 'client' | 'professional'
  final String? phone;
  final String? avatarUrl;
  final DateTime createdAt;
  final bool isActive;
  final double rating;
  final int reviewCount;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.role,
    this.phone,
    this.avatarUrl,
    required this.createdAt,
    this.isActive = true,
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'role': role,
        'phone': phone,
        'avatarUrl': avatarUrl,
        'createdAt': createdAt.toIso8601String(),
        'isActive': isActive,
        'rating': rating,
        'reviewCount': reviewCount,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        name: map['name'] as String,
        email: map['email'] as String,
        passwordHash: map['passwordHash'] as String? ?? '',
        role: map['role'] as String,
        phone: map['phone'] as String?,
        avatarUrl: map['avatarUrl'] as String?,
        createdAt: DateTime.parse(map['createdAt'] as String),
        isActive: map['isActive'] as bool? ?? true,
        rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: map['reviewCount'] as int? ?? 0,
      );

  UserModel copyWith({
    String? name,
    String? phone,
    String? avatarUrl,
    double? rating,
    int? reviewCount,
  }) =>
      UserModel(
        id: id,
        name: name ?? this.name,
        email: email,
        passwordHash: passwordHash,
        role: role,
        phone: phone ?? this.phone,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        createdAt: createdAt,
        isActive: isActive,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
      );
}
