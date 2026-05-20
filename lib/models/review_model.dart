class ReviewModel {
  final String providerName;
  final String serviceType;
  final int rating;
  final String comment;
  final String date;
  final bool hasDispute;

  ReviewModel({
    required this.providerName,
    required this.serviceType,
    required this.rating,
    required this.comment,
    required this.date,
    this.hasDispute = false,
  });

  factory ReviewModel.fromJson(Map<String, dynamic> json) => ReviewModel(
        providerName: json['providerName'] ?? json['provider_name'] ?? '',
        serviceType: json['serviceType'] ?? json['service_type'] ?? '',
        rating: json['rating'] ?? 5,
        comment: json['comment'] ?? '',
        date: json['date'] ?? json['created_at']?.toString() ?? '',
        hasDispute: json['hasDispute'] ?? json['has_dispute'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'providerName': providerName,
        'serviceType': serviceType,
        'rating': rating,
        'comment': comment,
        'date': date,
        'hasDispute': hasDispute,
      };
}
