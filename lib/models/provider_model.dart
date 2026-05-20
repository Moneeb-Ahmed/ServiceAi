class ProviderModel {
  final String id;
  final String name;
  final String phone;
  final double rating;
  final String distance;
  final String travelTime;
  final int hourlyRate;
  final int estimatedPrice;
  final List<String> availableSlots;
  final String specialization;
  final int score;
  final int rank;
  final String whySelected;
  final Map<String, dynamic> priceBreakdown;
  final String? whyNotSelected;

  ProviderModel({
    required this.id,
    required this.name,
    required this.phone,
    required this.rating,
    required this.distance,
    required this.travelTime,
    required this.hourlyRate,
    required this.estimatedPrice,
    required this.availableSlots,
    required this.specialization,
    required this.score,
    required this.rank,
    required this.whySelected,
    required this.priceBreakdown,
    this.whyNotSelected,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    List<String> slots = [];
    if (json['availableSlots'] is List) {
      slots =
          (json['availableSlots'] as List).map((s) => s.toString()).toList();
    }

    Map<String, dynamic> breakdown = {};
    if (json['priceBreakdown'] is Map) {
      breakdown = Map<String, dynamic>.from(json['priceBreakdown'] as Map);
    }

    return ProviderModel(
      id: json['id']?.toString() ?? json['providerId']?.toString() ?? '',
      name: json['name']?.toString() ?? json['providerName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      rating: (json['rating'] as num?)?.toDouble() ?? 0.0,
      distance: json['distance']?.toString() ?? 'N/A',
      travelTime: json['travelTime']?.toString() ?? 'N/A',
      hourlyRate: (json['hourlyRate'] as num?)?.toInt() ?? 0,
      estimatedPrice: (json['estimatedPrice'] as num?)?.toInt() ??
          (json['price'] as num?)?.toInt() ??
          0,
      availableSlots: slots,
      specialization: json['specialization']?.toString() ??
          json['serviceType']?.toString() ??
          '',
      score: (json['score'] as num?)?.toInt() ?? 0,
      rank: (json['rank'] as num?)?.toInt() ?? 0,
      whySelected: json['whySelected']?.toString() ?? '',
      priceBreakdown: breakdown,
      whyNotSelected: json['whyNotSelected']?.toString(),
    );
  }
}
