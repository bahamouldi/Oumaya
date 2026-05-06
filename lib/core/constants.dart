class AppConstants {
  static const String appName = 'ServiceBooking';
  static const String version = '1.0.0';

  // Hive box names
  static const String usersBox = 'users';
  static const String servicesBox = 'services';
  static const String reservationsBox = 'reservations';
  static const String couponsBox = 'coupons';
  static const String timeSlotsBox = 'timeSlots';
  static const String categoriesBox = 'categories';
  static const String settingsBox = 'settings';

  // Shared prefs keys
  static const String currentUserKey = 'currentUser';
  static const String isLoggedInKey = 'isLoggedIn';
  static const String userRoleKey = 'userRole';

  // User roles
  static const String roleClient = 'client';
  static const String rolePro = 'professional';
  static const String roleAdmin = 'admin';

  // Reservation statuses
  static const String statusPending = 'pending';
  static const String statusConfirmed = 'confirmed';
  static const String statusCancelled = 'cancelled';
  static const String statusCompleted = 'completed';

  // Payment methods
  static const String paymentCash = 'cash';
  static const String paymentCard = 'card';
  static const String paymentSimulated = 'simulated';

  // Demo accounts
  static const String demoClientEmail = 'client@demo.com';
  static const String demoClientPassword = 'demo123';
  static const String demoProEmail = 'pro@demo.com';
  static const String demoProPassword = 'demo123';
}
