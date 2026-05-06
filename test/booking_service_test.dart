import 'package:flutter_test/flutter_test.dart';
import 'package:service_booking/models/coupon_model.dart';
import 'package:service_booking/models/service_model.dart';

// Utility tests for booking logic (no Firebase / SharedPreferences needed)
void main() {
  group('Booking price calculations', () {
    final service = ServiceModel(
      id: 's1',
      name: 'Test Service',
      description: 'desc',
      categoryId: 'cat1',
      price: 80.0,
      durationMinutes: 60,
      providerId: 'p1',
      providerName: 'Pro',
      createdAt: DateTime.now(),
    );

    test('no coupon => full price', () {
      final price = service.price;
      final discount = 0.0;
      expect(price - discount, 80.0);
    });

    test('10% coupon => correct discount', () {
      final coupon = CouponModel(
        id: 'c1',
        code: 'TEN',
        description: '10%',
        discountPercent: 10.0,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      final discount = coupon.calculateDiscount(service.price);
      expect(discount, 8.0);
      expect(service.price - discount, 72.0);
    });

    test('coupon with max cap applied correctly', () {
      final coupon = CouponModel(
        id: 'c2',
        code: 'CAP5',
        description: '50% off, max 5€',
        discountPercent: 50.0,
        maxDiscountAmount: 5.0,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      final discount = coupon.calculateDiscount(service.price);
      expect(discount, 5.0); // would be 40, capped at 5
    });

    test('inactive coupon gives no discount', () {
      final coupon = CouponModel(
        id: 'c3',
        code: 'OFF',
        description: '20% off',
        discountPercent: 20.0,
        isActive: false,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(coupon.isValid, false);
      expect(coupon.calculateDiscount(service.price), 0.0);
    });

    test('usage limit reached => invalid', () {
      final coupon = CouponModel(
        id: 'c4',
        code: 'FULL',
        description: '10%',
        discountPercent: 10.0,
        usageLimit: 10,
        usageCount: 10,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(coupon.isValid, false);
    });
  });

  group('Service model validation', () {
    test('duration calculation', () {
      final svc = ServiceModel(
        id: 's2', name: 'Short', description: 'd', categoryId: 'c1',
        price: 20.0, durationMinutes: 30, providerId: 'p1', providerName: 'P',
        createdAt: DateTime.now(),
      );
      expect(svc.durationMinutes, 30);
    });

    test('featured flag toggles correctly', () {
      final svc = ServiceModel(
        id: 's3', name: 'Test', description: 'd', categoryId: 'c1',
        price: 50.0, durationMinutes: 60, providerId: 'p1', providerName: 'P',
        isFeatured: false, createdAt: DateTime.now(),
      );
      final featured = svc.copyWith(isFeatured: true);
      expect(svc.isFeatured, false);
      expect(featured.isFeatured, true);
    });
  });
}
