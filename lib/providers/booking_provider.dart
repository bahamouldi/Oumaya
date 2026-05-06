import 'package:flutter/foundation.dart';
import '../models/reservation_model.dart';
import '../models/time_slot_model.dart';
import '../models/service_model.dart';
import '../models/coupon_model.dart';
import '../services/booking_service.dart';
import '../services/data_service.dart';
import '../services/notification_service.dart';

class BookingProvider extends ChangeNotifier {
  List<ReservationModel> _clientReservations = [];
  List<ReservationModel> _providerReservations = [];
  List<TimeSlotModel> _availableSlots = [];
  CouponModel? _appliedCoupon;
  bool _loading = false;
  String? _error;

  List<ReservationModel> get clientReservations => _clientReservations;
  List<ReservationModel> get providerReservations => _providerReservations;
  List<TimeSlotModel> get availableSlots => _availableSlots;
  CouponModel? get appliedCoupon => _appliedCoupon;
  bool get loading => _loading;
  String? get error => _error;

  void loadClientReservations(String clientId) {
    _clientReservations = DataService.instance.getReservationsForClient(clientId);
    notifyListeners();
  }

  void loadProviderReservations(String providerId) {
    _providerReservations = DataService.instance.getReservationsForProvider(providerId);
    notifyListeners();
  }

  void loadSlotsForDate(String serviceId, DateTime date) {
    _availableSlots = DataService.instance.getTimeSlotsForService(serviceId, date);
    notifyListeners();
  }

  bool applyCoupon(String code) {
    final coupon = DataService.instance.getCouponByCode(code);
    if (coupon == null) {
      _error = 'Code promo invalide ou expiré.';
      notifyListeners();
      return false;
    }
    _appliedCoupon = coupon;
    _error = null;
    notifyListeners();
    return true;
  }

  void removeCoupon() {
    _appliedCoupon = null;
    notifyListeners();
  }

  Future<bool> createReservation({
    required String clientId,
    required String clientName,
    required ServiceModel service,
    required TimeSlotModel slot,
    String paymentMethod = 'cash',
    String? notes,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final reservation = await BookingService.instance.createReservation(
        clientId: clientId,
        clientName: clientName,
        service: service,
        slot: slot,
        coupon: _appliedCoupon,
        paymentMethod: paymentMethod,
        notes: notes,
      );
      _clientReservations.insert(0, reservation);
      _availableSlots.removeWhere((s) => s.id == slot.id);
      _appliedCoupon = null;
      await NotificationService.instance.showBookingConfirmation(reservation);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelReservation(String reservationId) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final updated = await BookingService.instance.cancelReservation(reservationId);
      _updateLocalReservation(updated, isClient: true);
      _updateLocalReservation(updated, isClient: false);
      await NotificationService.instance.showBookingCancellation(updated);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStatus(String reservationId, String status) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final updated = await BookingService.instance.updateReservationStatus(reservationId, status);
      _updateLocalReservation(updated, isClient: false);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addReview({
    required String reservationId,
    required double rating,
    required String review,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final updated = await BookingService.instance.addReview(
        reservationId: reservationId,
        rating: rating,
        review: review,
      );
      _updateLocalReservation(updated, isClient: true);
      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Map<String, dynamic> getDashboardStats(String providerId) =>
      BookingService.instance.getDashboardStats(providerId);

  void _updateLocalReservation(ReservationModel updated, {required bool isClient}) {
    final list = isClient ? _clientReservations : _providerReservations;
    final idx = list.indexWhere((r) => r.id == updated.id);
    if (idx >= 0) list[idx] = updated;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
