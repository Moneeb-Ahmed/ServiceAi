class BookingModel {
  final String bookingId;
  final String providerName;
  final String providerId;
  final String serviceType;
  final String date;
  final String time;
  final int price;
  String status;
  final bool whatsappSentToUser;
  final bool whatsappSentToProvider;
  final Map<String, dynamic> priceBreakdown;
  final String? location;
  final DateTime createdAt;
  final String? sessionId;
  final double? providerRating;

  BookingModel({
    required this.bookingId,
    required this.providerName,
    required this.providerId,
    required this.serviceType,
    required this.date,
    required this.time,
    required this.price,
    this.status = 'Confirmed',
    this.whatsappSentToUser = false,
    this.whatsappSentToProvider = false,
    required this.priceBreakdown,
    this.location,
    DateTime? createdAt,
    this.sessionId,
    this.providerRating,
  }) : createdAt = createdAt ?? DateTime.now();

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> breakdown = {};
    if (json['priceBreakdown'] is Map) {
      breakdown = Map<String, dynamic>.from(json['priceBreakdown'] as Map);
    } else if (json['price_breakdown'] is Map) {
      breakdown = Map<String, dynamic>.from(json['price_breakdown'] as Map);
    }

    final pName = json['providerName']?.toString() ??
        json['provider_name']?.toString() ??
        json['provider']?['name']?.toString() ??
        '';
    var sType = json['serviceType']?.toString() ??
        json['service_type']?.toString() ??
        '';
    if (sType.isEmpty && pName.isNotEmpty) {
      final lower = pName.toLowerCase();
      if (lower.contains('ac')) {
        sType = 'AC Repair';
      } else if (lower.contains('plumb')) {
        sType = 'Plumber';
      } else if (lower.contains('elect')) {
        sType = 'Electrician';
      } else if (lower.contains('clean')) {
        sType = 'Cleaning';
      } else if (lower.contains('paint')) {
        sType = 'Painting';
      } else {
        sType = 'Home Service';
      }
    }

    return BookingModel(
      bookingId: json['bookingId']?.toString() ??
          json['booking_id']?.toString() ??
          json['id']?.toString() ??
          'SRV-${DateTime.now().millisecondsSinceEpoch}',
      providerName: pName,
      providerId: json['providerId']?.toString() ??
          json['provider_id']?.toString() ??
          '',
      serviceType: sType,
      date: json['date']?.toString() ?? '',
      time: json['time']?.toString() ?? '',
      price: (json['price'] as num?)?.toInt() ??
          (json['totalPrice'] as num?)?.toInt() ??
          0,
      status: json['status']?.toString() ?? 'Confirmed',
      whatsappSentToUser: json['whatsappSentToUser'] as bool? ??
          json['whatsapp_sent_user'] as bool? ??
          false,
      whatsappSentToProvider: json['whatsappSentToProvider'] as bool? ??
          json['whatsapp_sent_provider'] as bool? ??
          false,
      priceBreakdown: breakdown,
      location: json['location']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
          : json['created_at'] != null
              ? DateTime.tryParse(json['created_at'].toString()) ??
                  DateTime.now()
              : DateTime.now(),
      sessionId:
          json['sessionId']?.toString() ?? json['session_id']?.toString(),
      providerRating: (json['providers']?['rating'] as num?)?.toDouble() ??
          (json['providerRating'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'bookingId': bookingId,
        'providerName': providerName,
        'providerId': providerId,
        'serviceType': serviceType,
        'date': date,
        'time': time,
        'price': price,
        'status': status,
        'whatsappSentToUser': whatsappSentToUser,
        'whatsappSentToProvider': whatsappSentToProvider,
        'priceBreakdown': priceBreakdown,
        'location': location,
        'createdAt': createdAt.toIso8601String(),
        'sessionId': sessionId,
        'providerRating': providerRating,
      };
}
