import '../l10n/app_strings.dart';

enum BookingStatus { pending, confirmedDemo, cancelled }

class Booking {
  const Booking({
    required this.id,
    required this.eventId,
    required this.userEmail,
    required this.ticketCount,
    required this.unitPrice,
    required this.createdAt,
    required this.status,
  });

  final String id;
  final String eventId;
  final String userEmail;
  final int ticketCount;
  final double? unitPrice;
  final DateTime createdAt;
  final BookingStatus status;

  double? get total => unitPrice == null ? null : unitPrice! * ticketCount;

  String get statusLabel => switch (status) {
    BookingStatus.pending => 'En attente',
    BookingStatus.confirmedDemo => 'Confirmée (démo, non transmise)',
    BookingStatus.cancelled => 'Annulée',
  };

  String statusLabelFor(String languageCode) => switch (status) {
    BookingStatus.pending => AppStrings.text(languageCode, 'statusPending'),
    BookingStatus.confirmedDemo => AppStrings.text(
      languageCode,
      'statusConfirmedDemo',
    ),
    BookingStatus.cancelled => AppStrings.text(languageCode, 'statusCancelled'),
  };

  Map<String, Object?> toJson() => {
    'id': id,
    'eventId': eventId,
    'userEmail': userEmail,
    'ticketCount': ticketCount,
    'unitPrice': unitPrice,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
  };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: json['id'] as String,
    eventId: json['eventId'] as String,
    userEmail: json['userEmail'] as String,
    ticketCount: (json['ticketCount'] as num).toInt(),
    unitPrice: (json['unitPrice'] as num?)?.toDouble(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    status: BookingStatus.values.firstWhere(
      (status) => status.name == json['status'],
      orElse: () => BookingStatus.pending,
    ),
  );
}
