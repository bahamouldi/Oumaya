class ReservationModel {
  final String id;
  final String clientId;
  final String clientName;
  final String serviceId;
  final String serviceName;
  final String providerId;
  final String providerName;
  final String timeSlotId;
  final DateTime date;
  final String startTime;
  final String endTime;
  final double price;
  final double discount;
  final String? couponCode;
  final String status; // pending | confirmed | cancelled | completed
  final String paymentMethod;
  final bool isPaid;
  final DateTime createdAt;
  final String? notes;
  final double? clientRating;
  final String? clientReview;

  const ReservationModel({
    required this.id,
    required this.clientId,
    required this.clientName,
    required this.serviceId,
    required this.serviceName,
    required this.providerId,
    required this.providerName,
    required this.timeSlotId,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.price,
    this.discount = 0.0,
    this.couponCode,
    required this.status,
    this.paymentMethod = 'cash',
    this.isPaid = false,
    required this.createdAt,
    this.notes,
    this.clientRating,
    this.clientReview,
  });

  double get finalPrice => price - discount;

  Map<String, dynamic> toMap() => {
        'id': id,
        'clientId': clientId,
        'clientName': clientName,
        'serviceId': serviceId,
        'serviceName': serviceName,
        'providerId': providerId,
        'providerName': providerName,
        'timeSlotId': timeSlotId,
        'date': date.toIso8601String(),
        'startTime': startTime,
        'endTime': endTime,
        'price': price,
        'discount': discount,
        'couponCode': couponCode,
        'status': status,
        'paymentMethod': paymentMethod,
        'isPaid': isPaid,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
        'clientRating': clientRating,
        'clientReview': clientReview,
      };

  factory ReservationModel.fromMap(Map<String, dynamic> map) => ReservationModel(
        id: map['id'] as String,
        clientId: map['clientId'] as String,
        clientName: map['clientName'] as String,
        serviceId: map['serviceId'] as String,
        serviceName: map['serviceName'] as String,
        providerId: map['providerId'] as String,
        providerName: map['providerName'] as String,
        timeSlotId: map['timeSlotId'] as String,
        date: DateTime.parse(map['date'] as String),
        startTime: map['startTime'] as String,
        endTime: map['endTime'] as String,
        price: (map['price'] as num).toDouble(),
        discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
        couponCode: map['couponCode'] as String?,
        status: map['status'] as String,
        paymentMethod: map['paymentMethod'] as String? ?? 'cash',
        isPaid: map['isPaid'] as bool? ?? false,
        createdAt: DateTime.parse(map['createdAt'] as String),
        notes: map['notes'] as String?,
        clientRating: (map['clientRating'] as num?)?.toDouble(),
        clientReview: map['clientReview'] as String?,
      );

  ReservationModel copyWith({
    String? status,
    bool? isPaid,
    double? clientRating,
    String? clientReview,
    String? notes,
  }) =>
      ReservationModel(
        id: id,
        clientId: clientId,
        clientName: clientName,
        serviceId: serviceId,
        serviceName: serviceName,
        providerId: providerId,
        providerName: providerName,
        timeSlotId: timeSlotId,
        date: date,
        startTime: startTime,
        endTime: endTime,
        price: price,
        discount: discount,
        couponCode: couponCode,
        status: status ?? this.status,
        paymentMethod: paymentMethod,
        isPaid: isPaid ?? this.isPaid,
        createdAt: createdAt,
        notes: notes ?? this.notes,
        clientRating: clientRating ?? this.clientRating,
        clientReview: clientReview ?? this.clientReview,
      );
}
