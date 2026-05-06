import 'dart:math';
import '../models/reservation_model.dart';
import '../models/time_slot_model.dart';
import '../models/coupon_model.dart';
import '../models/service_model.dart';
import 'data_service.dart';

class BookingService {
  static BookingService? _instance;
  static BookingService get instance => _instance ??= BookingService._();
  BookingService._();

  Future<ReservationModel> createReservation({
    required String clientId,
    required String clientName,
    required ServiceModel service,
    required TimeSlotModel slot,
    CouponModel? coupon,
    String paymentMethod = 'cash',
    String? notes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (!slot.isAvailable) throw Exception('Ce créneau n\'est plus disponible.');

    final discount = coupon?.calculateDiscount(service.price) ?? 0.0;

    final reservation = ReservationModel(
      id: _generateId('res'),
      clientId: clientId,
      clientName: clientName,
      serviceId: service.id,
      serviceName: service.name,
      providerId: service.providerId,
      providerName: service.providerName,
      timeSlotId: slot.id,
      date: slot.date,
      startTime: slot.startTime,
      endTime: slot.endTime,
      price: service.price,
      discount: discount,
      couponCode: coupon?.code,
      status: 'confirmed',
      paymentMethod: paymentMethod,
      createdAt: DateTime.now(),
      notes: notes,
    );

    await DataService.instance.upsertReservation(reservation);

    // Mark slot as unavailable
    final updatedSlot = slot.copyWith(isAvailable: false, reservationId: reservation.id);
    await DataService.instance.upsertTimeSlot(updatedSlot);

    // Increment coupon usage
    if (coupon != null) {
      final updatedCoupon = coupon.copyWith(usageCount: coupon.usageCount + 1);
      await DataService.instance.upsertCoupon(updatedCoupon);
    }

    return reservation;
  }

  Future<ReservationModel> cancelReservation(String reservationId) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final reservations = DataService.instance.getReservations();
    final reservation = reservations.firstWhere((r) => r.id == reservationId);

    if (reservation.status == 'cancelled') {
      throw Exception('Cette réservation est déjà annulée.');
    }
    if (reservation.status == 'completed') {
      throw Exception('Impossible d\'annuler une réservation terminée.');
    }
    final hoursDiff = reservation.date.difference(DateTime.now()).inHours;
    if (hoursDiff < 2) {
      throw Exception('Annulation impossible moins de 2h avant le rendez-vous.');
    }

    final updated = reservation.copyWith(status: 'cancelled');
    await DataService.instance.upsertReservation(updated);

    // Free the slot
    final slots = DataService.instance.getTimeSlots();
    try {
      final slot = slots.firstWhere((s) => s.id == reservation.timeSlotId);
      final updatedSlot = slot.copyWith(isAvailable: true, reservationId: null);
      await DataService.instance.upsertTimeSlot(updatedSlot);
    } catch (_) {}

    return updated;
  }

  Future<ReservationModel> updateReservationStatus(
      String reservationId, String status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final reservations = DataService.instance.getReservations();
    final reservation = reservations.firstWhere((r) => r.id == reservationId);
    final updated = reservation.copyWith(status: status);
    await DataService.instance.upsertReservation(updated);
    return updated;
  }

  Future<ReservationModel> addReview({
    required String reservationId,
    required double rating,
    required String review,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    final reservations = DataService.instance.getReservations();
    final reservation = reservations.firstWhere((r) => r.id == reservationId);
    final updated = reservation.copyWith(clientRating: rating, clientReview: review);
    await DataService.instance.upsertReservation(updated);

    // Update service rating
    final service = DataService.instance.getServiceById(reservation.serviceId);
    if (service != null) {
      final newCount = service.reviewCount + 1;
      final newRating = ((service.rating * service.reviewCount) + rating) / newCount;
      final updatedService = service.copyWith(rating: newRating, reviewCount: newCount);
      await DataService.instance.upsertService(updatedService);
    }

    return updated;
  }

  Map<String, dynamic> getDashboardStats(String providerId) {
    final reservations = DataService.instance.getReservationsForProvider(providerId);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);

    final todayRes = reservations.where((r) {
      final d = DateTime(r.date.year, r.date.month, r.date.day);
      return d == today && r.status != 'cancelled';
    }).toList();

    final monthRes = reservations.where((r) {
      return r.date.isAfter(monthStart) && r.status != 'cancelled';
    }).toList();

    final revenue = monthRes.fold<double>(0, (sum, r) => sum + r.finalPrice);
    final pending = reservations.where((r) => r.status == 'pending').length;
    final confirmed = reservations.where((r) => r.status == 'confirmed').length;

    // Monthly revenue for last 6 months
    final monthlyRevenue = <String, double>{};
    for (int i = 5; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final label = '${m.month.toString().padLeft(2, '0')}/${m.year}';
      final mEnd = DateTime(m.year, m.month + 1, 1);
      final mRevenue = reservations
          .where((r) =>
              r.date.isAfter(m.subtract(const Duration(days: 1))) &&
              r.date.isBefore(mEnd) &&
              r.status != 'cancelled')
          .fold<double>(0, (s, r) => s + r.finalPrice);
      monthlyRevenue[label] = mRevenue;
    }

    return {
      'totalReservations': reservations.length,
      'todayReservations': todayRes.length,
      'monthReservations': monthRes.length,
      'monthRevenue': revenue,
      'pendingCount': pending,
      'confirmedCount': confirmed,
      'monthlyRevenue': monthlyRevenue,
    };
  }

  String _generateId(String prefix) {
    final rng = Random();
    return '${prefix}_${DateTime.now().millisecondsSinceEpoch}_${rng.nextInt(9999)}';
  }
}
