class TimeSlotModel {
  final String id;
  final String serviceId;
  final String providerId;
  final DateTime date;
  final String startTime; // "HH:mm"
  final String endTime;   // "HH:mm"
  final bool isAvailable;
  final String? reservationId;

  const TimeSlotModel({
    required this.id,
    required this.serviceId,
    required this.providerId,
    required this.date,
    required this.startTime,
    required this.endTime,
    this.isAvailable = true,
    this.reservationId,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'serviceId': serviceId,
        'providerId': providerId,
        'date': date.toIso8601String(),
        'startTime': startTime,
        'endTime': endTime,
        'isAvailable': isAvailable,
        'reservationId': reservationId,
      };

  factory TimeSlotModel.fromMap(Map<String, dynamic> map) => TimeSlotModel(
        id: map['id'] as String,
        serviceId: map['serviceId'] as String,
        providerId: map['providerId'] as String,
        date: DateTime.parse(map['date'] as String),
        startTime: map['startTime'] as String,
        endTime: map['endTime'] as String,
        isAvailable: map['isAvailable'] as bool? ?? true,
        reservationId: map['reservationId'] as String?,
      );

  TimeSlotModel copyWith({bool? isAvailable, String? reservationId}) =>
      TimeSlotModel(
        id: id,
        serviceId: serviceId,
        providerId: providerId,
        date: date,
        startTime: startTime,
        endTime: endTime,
        isAvailable: isAvailable ?? this.isAvailable,
        reservationId: reservationId ?? this.reservationId,
      );
}
