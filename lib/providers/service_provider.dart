import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/service_model.dart';
import '../models/category_model.dart';
import '../models/time_slot_model.dart';
import '../models/coupon_model.dart';
import '../services/data_service.dart';

class ServiceProvider extends ChangeNotifier {
  List<ServiceModel> _services = [];
  List<CategoryModel> _categories = [];
  String? _selectedCategoryId;
  String _searchQuery = '';
  bool _loading = false;

  List<ServiceModel> get services => _services;
  List<CategoryModel> get categories => _categories;
  String? get selectedCategoryId => _selectedCategoryId;
  bool get loading => _loading;

  List<ServiceModel> get filteredServices {
    var list = _services.where((s) => s.isActive).toList();
    if (_selectedCategoryId != null) {
      list = list.where((s) => s.categoryId == _selectedCategoryId).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((s) =>
          s.name.toLowerCase().contains(q) ||
          s.description.toLowerCase().contains(q) ||
          s.providerName.toLowerCase().contains(q) ||
          s.tags.any((t) => t.toLowerCase().contains(q))).toList();
    }
    return list;
  }

  List<ServiceModel> get featuredServices =>
      _services.where((s) => s.isFeatured && s.isActive).toList();

  List<ServiceModel> getServicesByProvider(String providerId) =>
      _services.where((s) => s.providerId == providerId).toList();

  void load() {
    _services = DataService.instance.getServices();
    _categories = DataService.instance.getCategories();
    notifyListeners();
  }

  void selectCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<bool> saveService(ServiceModel service) async {
    _loading = true;
    notifyListeners();
    try {
      await DataService.instance.upsertService(service);
      load();
      _loading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteService(String id) async {
    _loading = true;
    notifyListeners();
    try {
      await DataService.instance.deleteService(id);
      load();
      _loading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleFeatured(ServiceModel service) async {
    final updated = service.copyWith(isFeatured: !service.isFeatured);
    return saveService(updated);
  }

  // ─── Time slots management ────────────────────────────────────────────────

  List<TimeSlotModel> getSlotsForProvider(String providerId) =>
      DataService.instance.getTimeSlots().where((s) => s.providerId == providerId).toList();

  Future<void> generateWeeklySlots({
    required String serviceId,
    required String providerId,
    required DateTime weekStart,
    required List<String> times,
    required int durationMinutes,
  }) async {
    final slots = <TimeSlotModel>[];
    for (int i = 0; i < 5; i++) {
      final date = weekStart.add(Duration(days: i));
      for (final time in times) {
        final parts = time.split(':');
        final startMin = int.parse(parts[0]) * 60 + int.parse(parts[1]);
        final endMin = startMin + durationMinutes;
        final endH = (endMin ~/ 60).toString().padLeft(2, '0');
        final endM = (endMin % 60).toString().padLeft(2, '0');
        slots.add(TimeSlotModel(
          id: 'slot_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}',
          serviceId: serviceId,
          providerId: providerId,
          date: date,
          startTime: time,
          endTime: '$endH:$endM',
        ));
      }
    }
    for (final s in slots) {
      await DataService.instance.upsertTimeSlot(s);
    }
    notifyListeners();
  }

  // ─── Coupon management ────────────────────────────────────────────────────

  List<CouponModel> getCoupons() => DataService.instance.getCoupons();

  Future<bool> saveCoupon(CouponModel coupon) async {
    try {
      await DataService.instance.upsertCoupon(coupon);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> deleteCoupon(String id) async {
    try {
      await DataService.instance.deleteCoupon(id);
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  String generateServiceId() =>
      'svc_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';

  String generateCouponId() =>
      'coup_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(9999)}';
}
