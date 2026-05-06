import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../models/service_model.dart';
import '../models/time_slot_model.dart';
import '../models/reservation_model.dart';
import '../models/coupon_model.dart';

class DataService {
  static DataService? _instance;
  static DataService get instance => _instance ??= DataService._();
  DataService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    if (!_isSeeded()) await _seedData();
  }

  bool _isSeeded() => _prefs!.getBool('_seeded') ?? false;

  // ─── Categories ───────────────────────────────────────────────────────────

  List<CategoryModel> getCategories() {
    final raw = _prefs!.getString('categories');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => CategoryModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveCategories(List<CategoryModel> cats) async {
    await _prefs!.setString('categories', jsonEncode(cats.map((c) => c.toMap()).toList()));
  }

  // ─── Users ────────────────────────────────────────────────────────────────

  List<UserModel> getUsers() {
    final raw = _prefs!.getString('users');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => UserModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveUsers(List<UserModel> users) async {
    await _prefs!.setString('users', jsonEncode(users.map((u) => u.toMap()).toList()));
  }

  UserModel? getUserById(String id) {
    try {
      return getUsers().firstWhere((u) => u.id == id);
    } catch (_) {
      return null;
    }
  }

  UserModel? getUserByEmail(String email) {
    try {
      return getUsers().firstWhere((u) => u.email.toLowerCase() == email.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  Future<void> upsertUser(UserModel user) async {
    final users = getUsers();
    final idx = users.indexWhere((u) => u.id == user.id);
    if (idx >= 0) {
      users[idx] = user;
    } else {
      users.add(user);
    }
    await saveUsers(users);
  }

  // ─── Services ─────────────────────────────────────────────────────────────

  List<ServiceModel> getServices() {
    final raw = _prefs!.getString('services');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => ServiceModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveServices(List<ServiceModel> services) async {
    await _prefs!.setString('services', jsonEncode(services.map((s) => s.toMap()).toList()));
  }

  ServiceModel? getServiceById(String id) {
    try {
      return getServices().firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> upsertService(ServiceModel service) async {
    final services = getServices();
    final idx = services.indexWhere((s) => s.id == service.id);
    if (idx >= 0) {
      services[idx] = service;
    } else {
      services.add(service);
    }
    await saveServices(services);
  }

  Future<void> deleteService(String id) async {
    final services = getServices();
    services.removeWhere((s) => s.id == id);
    await saveServices(services);
  }

  // ─── Time Slots ───────────────────────────────────────────────────────────

  List<TimeSlotModel> getTimeSlots() {
    final raw = _prefs!.getString('timeSlots');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => TimeSlotModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveTimeSlots(List<TimeSlotModel> slots) async {
    await _prefs!.setString('timeSlots', jsonEncode(slots.map((s) => s.toMap()).toList()));
  }

  List<TimeSlotModel> getTimeSlotsForService(String serviceId, DateTime date) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    return getTimeSlots().where((s) {
      final slotDate = DateTime(s.date.year, s.date.month, s.date.day);
      return s.serviceId == serviceId && slotDate == normalizedDate;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  Future<void> upsertTimeSlot(TimeSlotModel slot) async {
    final slots = getTimeSlots();
    final idx = slots.indexWhere((s) => s.id == slot.id);
    if (idx >= 0) {
      slots[idx] = slot;
    } else {
      slots.add(slot);
    }
    await saveTimeSlots(slots);
  }

  Future<void> deleteTimeSlot(String id) async {
    final slots = getTimeSlots();
    slots.removeWhere((s) => s.id == id);
    await saveTimeSlots(slots);
  }

  // ─── Reservations ─────────────────────────────────────────────────────────

  List<ReservationModel> getReservations() {
    final raw = _prefs!.getString('reservations');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => ReservationModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveReservations(List<ReservationModel> reservations) async {
    await _prefs!.setString(
        'reservations', jsonEncode(reservations.map((r) => r.toMap()).toList()));
  }

  List<ReservationModel> getReservationsForClient(String clientId) {
    return getReservations()
        .where((r) => r.clientId == clientId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  List<ReservationModel> getReservationsForProvider(String providerId) {
    return getReservations()
        .where((r) => r.providerId == providerId)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> upsertReservation(ReservationModel reservation) async {
    final list = getReservations();
    final idx = list.indexWhere((r) => r.id == reservation.id);
    if (idx >= 0) {
      list[idx] = reservation;
    } else {
      list.add(reservation);
    }
    await saveReservations(list);
  }

  // ─── Coupons ──────────────────────────────────────────────────────────────

  List<CouponModel> getCoupons() {
    final raw = _prefs!.getString('coupons');
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => CouponModel.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveCoupons(List<CouponModel> coupons) async {
    await _prefs!.setString('coupons', jsonEncode(coupons.map((c) => c.toMap()).toList()));
  }

  CouponModel? getCouponByCode(String code) {
    try {
      return getCoupons().firstWhere(
          (c) => c.code.toUpperCase() == code.toUpperCase() && c.isValid);
    } catch (_) {
      return null;
    }
  }

  Future<void> upsertCoupon(CouponModel coupon) async {
    final coupons = getCoupons();
    final idx = coupons.indexWhere((c) => c.id == coupon.id);
    if (idx >= 0) {
      coupons[idx] = coupon;
    } else {
      coupons.add(coupon);
    }
    await saveCoupons(coupons);
  }

  Future<void> deleteCoupon(String id) async {
    final coupons = getCoupons();
    coupons.removeWhere((c) => c.id == id);
    await saveCoupons(coupons);
  }

  // ─── Seed data ────────────────────────────────────────────────────────────

  Future<void> _seedData() async {
    await _seedCategories();
    await _seedUsers();
    await _seedServices();
    await _seedTimeSlots();
    await _seedCoupons();
    await _seedReservations();
    await _prefs!.setBool('_seeded', true);
  }

  Future<void> _seedCategories() async {
    final cats = [
      CategoryModel(id: 'cat1', name: 'Coiffure', iconName: 'scissors', colorValue: 0xFF9C27B0, description: 'Coupes, colorations et soins capillaires'),
      CategoryModel(id: 'cat2', name: 'Réparation', iconName: 'build', colorValue: 0xFFFF5722, description: 'Réparation d\'appareils et véhicules'),
      CategoryModel(id: 'cat3', name: 'Cours', iconName: 'school', colorValue: 0xFF2196F3, description: 'Cours particuliers et formations'),
      CategoryModel(id: 'cat4', name: 'Beauté & Spa', iconName: 'spa', colorValue: 0xFFE91E63, description: 'Soins esthétiques et massage'),
      CategoryModel(id: 'cat5', name: 'Sport & Fitness', iconName: 'fitness', colorValue: 0xFF4CAF50, description: 'Coaching sportif et fitness'),
      CategoryModel(id: 'cat6', name: 'Maison', iconName: 'home', colorValue: 0xFF795548, description: 'Services à domicile et entretien'),
      CategoryModel(id: 'cat7', name: 'Santé', iconName: 'health', colorValue: 0xFF00BCD4, description: 'Consultations et soins médicaux'),
      CategoryModel(id: 'cat8', name: 'Animaux', iconName: 'pets', colorValue: 0xFF8BC34A, description: 'Soins et toilettage pour animaux'),
    ];
    await saveCategories(cats);
  }

  Future<void> _seedUsers() async {
    final now = DateTime.now();
    final users = [
      UserModel(id: 'pro1', name: 'Marie Dubois', email: 'pro@demo.com', passwordHash: 'demo123', role: 'professional', phone: '+33612345678', rating: 4.8, reviewCount: 124, createdAt: now.subtract(const Duration(days: 365))),
      UserModel(id: 'pro2', name: 'Jean Martin', email: 'jean@demo.com', passwordHash: 'demo123', role: 'professional', phone: '+33623456789', rating: 4.6, reviewCount: 87, createdAt: now.subtract(const Duration(days: 300))),
      UserModel(id: 'pro3', name: 'Sophie Laurent', email: 'sophie@demo.com', passwordHash: 'demo123', role: 'professional', phone: '+33634567890', rating: 4.9, reviewCount: 203, createdAt: now.subtract(const Duration(days: 200))),
      UserModel(id: 'client1', name: 'Alice Dupont', email: 'client@demo.com', passwordHash: 'demo123', role: 'client', phone: '+33645678901', createdAt: now.subtract(const Duration(days: 180))),
      UserModel(id: 'client2', name: 'Bob Leclerc', email: 'bob@demo.com', passwordHash: 'demo123', role: 'client', phone: '+33656789012', createdAt: now.subtract(const Duration(days: 90))),
    ];
    await saveUsers(users);
  }

  Future<void> _seedServices() async {
    final now = DateTime.now();
    final services = [
      ServiceModel(id: 'svc1', name: 'Coupe Femme', description: 'Coupe et brushing femme incluant shampooing, soin et coiffage. Résultat professionnel garanti.', categoryId: 'cat1', price: 45.0, durationMinutes: 60, providerId: 'pro1', providerName: 'Marie Dubois', rating: 4.8, reviewCount: 56, isFeatured: true, createdAt: now.subtract(const Duration(days: 300)), tags: ['coiffure', 'femme', 'brushing']),
      ServiceModel(id: 'svc2', name: 'Coupe Homme', description: 'Coupe classique ou moderne pour homme avec finition et styling.', categoryId: 'cat1', price: 25.0, durationMinutes: 30, providerId: 'pro1', providerName: 'Marie Dubois', rating: 4.7, reviewCount: 43, createdAt: now.subtract(const Duration(days: 280)), tags: ['coiffure', 'homme']),
      ServiceModel(id: 'svc3', name: 'Coloration Complète', description: 'Coloration professionnelle avec produits haute gamme. Couvre les cheveux blancs et sublimes vos couleurs.', categoryId: 'cat1', price: 80.0, durationMinutes: 120, providerId: 'pro1', providerName: 'Marie Dubois', rating: 4.9, reviewCount: 34, isFeatured: true, createdAt: now.subtract(const Duration(days: 250)), tags: ['coloration', 'femme']),
      ServiceModel(id: 'svc4', name: 'Réparation Smartphone', description: 'Réparation rapide de smartphones : écran brisé, batterie, connecteur. Diagnostic gratuit.', categoryId: 'cat2', price: 60.0, durationMinutes: 45, providerId: 'pro2', providerName: 'Jean Martin', rating: 4.6, reviewCount: 78, isFeatured: true, createdAt: now.subtract(const Duration(days: 200)), tags: ['smartphone', 'réparation', 'électronique']),
      ServiceModel(id: 'svc5', name: 'Cours de Guitare', description: 'Cours de guitare pour débutants et intermédiaires. Méthode personnalisée selon vos objectifs musicaux.', categoryId: 'cat3', price: 35.0, durationMinutes: 60, providerId: 'pro3', providerName: 'Sophie Laurent', rating: 4.9, reviewCount: 92, isFeatured: true, createdAt: now.subtract(const Duration(days: 180)), tags: ['musique', 'guitare', 'cours']),
      ServiceModel(id: 'svc6', name: 'Massage Relaxant', description: 'Massage suédois complet pour détendre les muscles et réduire le stress. Huiles essentielles incluses.', categoryId: 'cat4', price: 70.0, durationMinutes: 60, providerId: 'pro1', providerName: 'Marie Dubois', rating: 4.8, reviewCount: 45, createdAt: now.subtract(const Duration(days: 150)), tags: ['massage', 'relaxation', 'spa']),
      ServiceModel(id: 'svc7', name: 'Coaching Fitness', description: 'Séance de coaching fitness personnalisée. Programme adapté à votre niveau et vos objectifs.', categoryId: 'cat5', price: 50.0, durationMinutes: 60, providerId: 'pro2', providerName: 'Jean Martin', rating: 4.7, reviewCount: 38, createdAt: now.subtract(const Duration(days: 120)), tags: ['fitness', 'sport', 'coaching']),
      ServiceModel(id: 'svc8', name: 'Nettoyage Appartement', description: 'Service de nettoyage complet de votre appartement. Produits fournis, résultat impeccable.', categoryId: 'cat6', price: 80.0, durationMinutes: 180, providerId: 'pro3', providerName: 'Sophie Laurent', rating: 4.5, reviewCount: 62, createdAt: now.subtract(const Duration(days: 100)), tags: ['ménage', 'nettoyage', 'maison']),
      ServiceModel(id: 'svc9', name: 'Cours de Mathématiques', description: 'Soutien scolaire en mathématiques pour collège et lycée. Méthodes éprouvées pour progresser rapidement.', categoryId: 'cat3', price: 30.0, durationMinutes: 60, providerId: 'pro3', providerName: 'Sophie Laurent', rating: 4.8, reviewCount: 55, createdAt: now.subtract(const Duration(days: 90)), tags: ['maths', 'cours', 'scolaire']),
      ServiceModel(id: 'svc10', name: 'Toilettage Chien', description: 'Toilettage complet pour votre chien : bain, coupe, ongles. Votre animal repart beau et propre.', categoryId: 'cat8', price: 40.0, durationMinutes: 90, providerId: 'pro2', providerName: 'Jean Martin', rating: 4.6, reviewCount: 29, createdAt: now.subtract(const Duration(days: 60)), tags: ['chien', 'toilettage', 'animaux']),
    ];
    await saveServices(services);
  }

  Future<void> _seedTimeSlots() async {
    final slots = <TimeSlotModel>[];
    final now = DateTime.now();
    final times = ['09:00', '10:00', '11:00', '14:00', '15:00', '16:00', '17:00'];
    final durations = {'svc1': 60, 'svc2': 30, 'svc3': 120, 'svc4': 45, 'svc5': 60, 'svc6': 60, 'svc7': 60, 'svc8': 180, 'svc9': 60, 'svc10': 90};
    final providers = {'svc1': 'pro1', 'svc2': 'pro1', 'svc3': 'pro1', 'svc4': 'pro2', 'svc5': 'pro3', 'svc6': 'pro1', 'svc7': 'pro2', 'svc8': 'pro3', 'svc9': 'pro3', 'svc10': 'pro2'};

    int slotId = 1;
    for (int dayOffset = 1; dayOffset <= 30; dayOffset++) {
      final date = DateTime(now.year, now.month, now.day).add(Duration(days: dayOffset));
      if (date.weekday == DateTime.saturday || date.weekday == DateTime.sunday) continue;

      for (final svcId in durations.keys) {
        for (final time in times) {
          final dur = durations[svcId]!;
          final parts = time.split(':');
          final startMinutes = int.parse(parts[0]) * 60 + int.parse(parts[1]);
          final endMinutes = startMinutes + dur;
          final endH = (endMinutes ~/ 60).toString().padLeft(2, '0');
          final endM = (endMinutes % 60).toString().padLeft(2, '0');
          slots.add(TimeSlotModel(
            id: 'slot${slotId++}',
            serviceId: svcId,
            providerId: providers[svcId]!,
            date: date,
            startTime: time,
            endTime: '$endH:$endM',
          ));
        }
      }
    }
    await saveTimeSlots(slots);
  }

  Future<void> _seedCoupons() async {
    final coupons = [
      CouponModel(id: 'coup1', code: 'BIENVENUE20', description: '20% de réduction pour les nouveaux clients', discountPercent: 20.0, maxDiscountAmount: 15.0, expiresAt: DateTime.now().add(const Duration(days: 90)), usageLimit: 500),
      CouponModel(id: 'coup2', code: 'ETE10', description: '10% de réduction sur tous les services', discountPercent: 10.0, expiresAt: DateTime.now().add(const Duration(days: 30)), usageLimit: 200),
      CouponModel(id: 'coup3', code: 'COIFF15', description: '15% sur les services coiffure', discountPercent: 15.0, categoryId: 'cat1', expiresAt: DateTime.now().add(const Duration(days: 60))),
      CouponModel(id: 'coup4', code: 'BEAUTE25', description: '25% sur beauté & spa (min 50€)', discountPercent: 25.0, minOrderAmount: 50.0, maxDiscountAmount: 20.0, categoryId: 'cat4', expiresAt: DateTime.now().add(const Duration(days: 45))),
    ];
    await saveCoupons(coupons);
  }

  Future<void> _seedReservations() async {
    final now = DateTime.now();
    final reservations = [
      ReservationModel(id: 'res1', clientId: 'client1', clientName: 'Alice Dupont', serviceId: 'svc1', serviceName: 'Coupe Femme', providerId: 'pro1', providerName: 'Marie Dubois', timeSlotId: 'slot1', date: now.subtract(const Duration(days: 15)), startTime: '10:00', endTime: '11:00', price: 45.0, status: 'completed', isPaid: true, createdAt: now.subtract(const Duration(days: 16)), clientRating: 5.0, clientReview: 'Excellent service, très professionnelle!'),
      ReservationModel(id: 'res2', clientId: 'client1', clientName: 'Alice Dupont', serviceId: 'svc5', serviceName: 'Cours de Guitare', providerId: 'pro3', providerName: 'Sophie Laurent', timeSlotId: 'slot2', date: now.subtract(const Duration(days: 7)), startTime: '14:00', endTime: '15:00', price: 35.0, status: 'completed', isPaid: true, createdAt: now.subtract(const Duration(days: 8)), clientRating: 4.5, clientReview: 'Très bon cours, pédagogique et patient.'),
      ReservationModel(id: 'res3', clientId: 'client1', clientName: 'Alice Dupont', serviceId: 'svc4', serviceName: 'Réparation Smartphone', providerId: 'pro2', providerName: 'Jean Martin', timeSlotId: 'slot3', date: now.add(const Duration(days: 3)), startTime: '09:00', endTime: '09:45', price: 60.0, status: 'confirmed', isPaid: false, createdAt: now.subtract(const Duration(days: 1))),
      ReservationModel(id: 'res4', clientId: 'client1', clientName: 'Alice Dupont', serviceId: 'svc6', serviceName: 'Massage Relaxant', providerId: 'pro1', providerName: 'Marie Dubois', timeSlotId: 'slot4', date: now.add(const Duration(days: 7)), startTime: '15:00', endTime: '16:00', price: 70.0, discount: 14.0, couponCode: 'ETE10', status: 'pending', isPaid: false, createdAt: now),
    ];
    await saveReservations(reservations);
  }

  Future<void> resetData() async {
    await _prefs!.remove('_seeded');
    await _seedData();
  }
}
