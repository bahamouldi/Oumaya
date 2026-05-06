class ServiceModel {
  final String id;
  final String name;
  final String description;
  final String categoryId;
  final double price;
  final int durationMinutes;
  final String providerId;
  final String providerName;
  final String? imageUrl;
  final double rating;
  final int reviewCount;
  final bool isFeatured;
  final bool isActive;
  final DateTime createdAt;
  final List<String> tags;

  const ServiceModel({
    required this.id,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.price,
    required this.durationMinutes,
    required this.providerId,
    required this.providerName,
    this.imageUrl,
    this.rating = 0.0,
    this.reviewCount = 0,
    this.isFeatured = false,
    this.isActive = true,
    required this.createdAt,
    this.tags = const [],
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'categoryId': categoryId,
        'price': price,
        'durationMinutes': durationMinutes,
        'providerId': providerId,
        'providerName': providerName,
        'imageUrl': imageUrl,
        'rating': rating,
        'reviewCount': reviewCount,
        'isFeatured': isFeatured,
        'isActive': isActive,
        'createdAt': createdAt.toIso8601String(),
        'tags': tags,
      };

  factory ServiceModel.fromMap(Map<String, dynamic> map) => ServiceModel(
        id: map['id'] as String,
        name: map['name'] as String,
        description: map['description'] as String,
        categoryId: map['categoryId'] as String,
        price: (map['price'] as num).toDouble(),
        durationMinutes: map['durationMinutes'] as int,
        providerId: map['providerId'] as String,
        providerName: map['providerName'] as String,
        imageUrl: map['imageUrl'] as String?,
        rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
        reviewCount: map['reviewCount'] as int? ?? 0,
        isFeatured: map['isFeatured'] as bool? ?? false,
        isActive: map['isActive'] as bool? ?? true,
        createdAt: DateTime.parse(map['createdAt'] as String),
        tags: List<String>.from(map['tags'] as List? ?? []),
      );

  ServiceModel copyWith({
    String? name,
    String? description,
    double? price,
    int? durationMinutes,
    String? imageUrl,
    bool? isFeatured,
    bool? isActive,
    List<String>? tags,
    double? rating,
    int? reviewCount,
  }) =>
      ServiceModel(
        id: id,
        name: name ?? this.name,
        description: description ?? this.description,
        categoryId: categoryId,
        price: price ?? this.price,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        providerId: providerId,
        providerName: providerName,
        imageUrl: imageUrl ?? this.imageUrl,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        isFeatured: isFeatured ?? this.isFeatured,
        isActive: isActive ?? this.isActive,
        createdAt: createdAt,
        tags: tags ?? this.tags,
      );
}
