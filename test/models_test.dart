import 'package:flutter_test/flutter_test.dart';
import 'package:service_booking/models/user_model.dart';
import 'package:service_booking/models/service_model.dart';
import 'package:service_booking/models/reservation_model.dart';
import 'package:service_booking/models/coupon_model.dart';
import 'package:service_booking/models/time_slot_model.dart';

void main() {
  group('UserModel', () {
    test('serialization round-trip', () {
      final user = UserModel(
        id: 'u1',
        name: 'Alice Dupont',
        email: 'alice@test.com',
        passwordHash: 'hash123',
        role: 'client',
        phone: '+33612345678',
        createdAt: DateTime(2024, 1, 15),
      );
      final map = user.toMap();
      final restored = UserModel.fromMap(map);
      expect(restored.id, user.id);
      expect(restored.name, user.name);
      expect(restored.email, user.email);
      expect(restored.role, user.role);
      expect(restored.phone, user.phone);
    });

    test('copyWith preserves id and email', () {
      final user = UserModel(
        id: 'u1', name: 'Alice', email: 'alice@test.com',
        passwordHash: 'h', role: 'client', createdAt: DateTime.now(),
      );
      final updated = user.copyWith(name: 'Alice B.');
      expect(updated.id, 'u1');
      expect(updated.email, 'alice@test.com');
      expect(updated.name, 'Alice B.');
    });
  });

  group('ServiceModel', () {
    test('serialization round-trip', () {
      final svc = ServiceModel(
        id: 's1',
        name: 'Coupe Femme',
        description: 'Coupe et brushing',
        categoryId: 'cat1',
        price: 45.0,
        durationMinutes: 60,
        providerId: 'p1',
        providerName: 'Marie',
        isFeatured: true,
        tags: ['coiffure', 'femme'],
        createdAt: DateTime(2024, 3, 1),
      );
      final map = svc.toMap();
      final restored = ServiceModel.fromMap(map);
      expect(restored.id, svc.id);
      expect(restored.price, svc.price);
      expect(restored.durationMinutes, svc.durationMinutes);
      expect(restored.isFeatured, true);
      expect(restored.tags, ['coiffure', 'femme']);
    });

    test('copyWith does not mutate original', () {
      final svc = ServiceModel(
        id: 's1', name: 'Original', description: 'd', categoryId: 'c1',
        price: 50.0, durationMinutes: 30, providerId: 'p1', providerName: 'P',
        createdAt: DateTime.now(),
      );
      final updated = svc.copyWith(price: 60.0, isFeatured: true);
      expect(svc.price, 50.0);
      expect(updated.price, 60.0);
      expect(updated.isFeatured, true);
    });
  });

  group('CouponModel', () {
    test('valid coupon applies discount correctly', () {
      final coupon = CouponModel(
        id: 'c1',
        code: 'TEST20',
        description: '20% off',
        discountPercent: 20.0,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(coupon.isValid, true);
      expect(coupon.calculateDiscount(100.0), 20.0);
      expect(coupon.calculateDiscount(50.0), 10.0);
    });

    test('expired coupon returns zero discount', () {
      final coupon = CouponModel(
        id: 'c2',
        code: 'OLD10',
        description: '10% off',
        discountPercent: 10.0,
        expiresAt: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(coupon.isValid, false);
      expect(coupon.calculateDiscount(100.0), 0.0);
    });

    test('maxDiscountAmount is enforced', () {
      final coupon = CouponModel(
        id: 'c3',
        code: 'CAP',
        description: '50% off, max 10€',
        discountPercent: 50.0,
        maxDiscountAmount: 10.0,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(coupon.calculateDiscount(100.0), 10.0); // 50% of 100 = 50, capped at 10
      expect(coupon.calculateDiscount(10.0), 5.0);   // 50% of 10 = 5, under cap
    });

    test('minOrderAmount is enforced', () {
      final coupon = CouponModel(
        id: 'c4',
        code: 'MIN50',
        description: '20% off, min 50€',
        discountPercent: 20.0,
        minOrderAmount: 50.0,
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      );
      expect(coupon.calculateDiscount(40.0), 0.0);   // below min
      expect(coupon.calculateDiscount(50.0), 10.0);  // at min
      expect(coupon.calculateDiscount(100.0), 20.0); // above min
    });

    test('serialization round-trip', () {
      final coupon = CouponModel(
        id: 'c5',
        code: 'PROMO',
        description: 'Test promo',
        discountPercent: 15.0,
        maxDiscountAmount: 20.0,
        minOrderAmount: 30.0,
        expiresAt: DateTime(2025, 12, 31),
        usageLimit: 50,
        usageCount: 5,
      );
      final restored = CouponModel.fromMap(coupon.toMap());
      expect(restored.code, 'PROMO');
      expect(restored.discountPercent, 15.0);
      expect(restored.usageCount, 5);
      expect(restored.usageLimit, 50);
    });
  });

  group('ReservationModel', () {
    test('finalPrice subtracts discount', () {
      final res = ReservationModel(
        id: 'r1',
        clientId: 'c1',
        clientName: 'Alice',
        serviceId: 's1',
        serviceName: 'Coupe',
        providerId: 'p1',
        providerName: 'Marie',
        timeSlotId: 'ts1',
        date: DateTime.now(),
        startTime: '10:00',
        endTime: '11:00',
        price: 45.0,
        discount: 9.0,
        status: 'confirmed',
        createdAt: DateTime.now(),
      );
      expect(res.finalPrice, 36.0);
    });

    test('copyWith updates status', () {
      final res = ReservationModel(
        id: 'r1', clientId: 'c1', clientName: 'A', serviceId: 's1',
        serviceName: 'S', providerId: 'p1', providerName: 'P', timeSlotId: 'ts1',
        date: DateTime.now(), startTime: '10:00', endTime: '11:00',
        price: 30.0, status: 'pending', createdAt: DateTime.now(),
      );
      final updated = res.copyWith(status: 'confirmed');
      expect(res.status, 'pending');
      expect(updated.status, 'confirmed');
    });
  });

  group('TimeSlotModel', () {
    test('serialization round-trip', () {
      final slot = TimeSlotModel(
        id: 'ts1',
        serviceId: 's1',
        providerId: 'p1',
        date: DateTime(2025, 6, 10),
        startTime: '09:00',
        endTime: '10:00',
      );
      final restored = TimeSlotModel.fromMap(slot.toMap());
      expect(restored.id, 'ts1');
      expect(restored.startTime, '09:00');
      expect(restored.isAvailable, true);
    });

    test('copyWith marks slot unavailable', () {
      final slot = TimeSlotModel(
        id: 'ts1', serviceId: 's1', providerId: 'p1',
        date: DateTime.now(), startTime: '09:00', endTime: '10:00',
      );
      final booked = slot.copyWith(isAvailable: false, reservationId: 'r1');
      expect(slot.isAvailable, true);
      expect(booked.isAvailable, false);
      expect(booked.reservationId, 'r1');
    });
  });
}
