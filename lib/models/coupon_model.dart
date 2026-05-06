class CouponModel {
  final String id;
  final String code;
  final String description;
  final double discountPercent;
  final double? maxDiscountAmount;
  final double? minOrderAmount;
  final DateTime expiresAt;
  final int usageLimit;
  final int usageCount;
  final bool isActive;
  final String? categoryId;
  final String providerId;

  const CouponModel({
    required this.id,
    required this.code,
    required this.description,
    required this.discountPercent,
    this.maxDiscountAmount,
    this.minOrderAmount,
    required this.expiresAt,
    this.usageLimit = 100,
    this.usageCount = 0,
    this.isActive = true,
    this.categoryId,
    this.providerId = 'all',
  });

  bool get isValid =>
      isActive &&
      expiresAt.isAfter(DateTime.now()) &&
      usageCount < usageLimit;

  double calculateDiscount(double price) {
    if (!isValid) return 0.0;
    if (minOrderAmount != null && price < minOrderAmount!) return 0.0;
    double d = price * (discountPercent / 100);
    if (maxDiscountAmount != null && d > maxDiscountAmount!) d = maxDiscountAmount!;
    return d;
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'code': code,
        'description': description,
        'discountPercent': discountPercent,
        'maxDiscountAmount': maxDiscountAmount,
        'minOrderAmount': minOrderAmount,
        'expiresAt': expiresAt.toIso8601String(),
        'usageLimit': usageLimit,
        'usageCount': usageCount,
        'isActive': isActive,
        'categoryId': categoryId,
        'providerId': providerId,
      };

  factory CouponModel.fromMap(Map<String, dynamic> map) => CouponModel(
        id: map['id'] as String,
        code: map['code'] as String,
        description: map['description'] as String,
        discountPercent: (map['discountPercent'] as num).toDouble(),
        maxDiscountAmount: (map['maxDiscountAmount'] as num?)?.toDouble(),
        minOrderAmount: (map['minOrderAmount'] as num?)?.toDouble(),
        expiresAt: DateTime.parse(map['expiresAt'] as String),
        usageLimit: map['usageLimit'] as int? ?? 100,
        usageCount: map['usageCount'] as int? ?? 0,
        isActive: map['isActive'] as bool? ?? true,
        categoryId: map['categoryId'] as String?,
        providerId: map['providerId'] as String? ?? 'all',
      );

  CouponModel copyWith({int? usageCount, bool? isActive}) => CouponModel(
        id: id,
        code: code,
        description: description,
        discountPercent: discountPercent,
        maxDiscountAmount: maxDiscountAmount,
        minOrderAmount: minOrderAmount,
        expiresAt: expiresAt,
        usageLimit: usageLimit,
        usageCount: usageCount ?? this.usageCount,
        isActive: isActive ?? this.isActive,
        categoryId: categoryId,
        providerId: providerId,
      );
}
