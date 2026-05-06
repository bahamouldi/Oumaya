import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/reservation_model.dart';

class NotificationService {
  static NotificationService? _instance;
  static NotificationService get instance => _instance ??= NotificationService._();
  NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    await _plugin.initialize(settings);
    _initialized = true;
  }

  Future<void> showBookingConfirmation(ReservationModel reservation) async {
    if (!_initialized) return;
    await _show(
      id: reservation.id.hashCode,
      title: 'Réservation confirmée ✓',
      body: '${reservation.serviceName} le ${_formatDate(reservation.date)} à ${reservation.startTime}',
      channelId: 'booking',
      channelName: 'Réservations',
    );
  }

  Future<void> showBookingCancellation(ReservationModel reservation) async {
    if (!_initialized) return;
    await _show(
      id: reservation.id.hashCode + 1,
      title: 'Réservation annulée',
      body: '${reservation.serviceName} du ${_formatDate(reservation.date)} a été annulée.',
      channelId: 'booking',
      channelName: 'Réservations',
    );
  }

  Future<void> showReminder(ReservationModel reservation) async {
    if (!_initialized) return;
    await _show(
      id: reservation.id.hashCode + 2,
      title: 'Rappel de rendez-vous',
      body: '${reservation.serviceName} demain à ${reservation.startTime} avec ${reservation.providerName}',
      channelId: 'reminder',
      channelName: 'Rappels',
    );
  }

  Future<void> _show({
    required int id,
    required String title,
    required String body,
    required String channelId,
    required String channelName,
  }) async {
    final androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      importance: Importance.high,
      priority: Priority.high,
    );
    final details = NotificationDetails(android: androidDetails);
    await _plugin.show(id, title, body, details);
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
