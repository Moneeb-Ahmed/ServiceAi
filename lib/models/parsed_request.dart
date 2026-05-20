class ParsedRequest {
  final String serviceType;
  final String location;
  final String? date;
  final String? time;
  final String urgency;
  final String? budget;
  final String language;
  final int confidence;
  final String rawText;
  final bool confirmationNeeded;
  final String? confirmationQuestion;

  ParsedRequest({
    required this.serviceType,
    required this.location,
    this.date,
    this.time,
    required this.urgency,
    this.budget,
    required this.language,
    required this.confidence,
    required this.rawText,
    required this.confirmationNeeded,
    this.confirmationQuestion,
  });

  factory ParsedRequest.fromJson(Map<String, dynamic> json) {
    return ParsedRequest(
      serviceType: json['serviceType']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      date: json['date']?.toString(),
      time: json['time']?.toString(),
      urgency: json['urgency']?.toString() ?? 'normal',
      budget: json['budget']?.toString(),
      language: json['language']?.toString() ?? 'en',
      confidence: (json['confidence'] as num?)?.toInt() ?? 100,
      rawText: json['rawText']?.toString() ?? '',
      confirmationNeeded: json['confirmationNeeded'] as bool? ?? false,
      confirmationQuestion: json['confirmationQuestion']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'serviceType': serviceType,
        'location': location,
        'date': date,
        'time': time,
        'urgency': urgency,
        'budget': budget,
        'language': language,
        'confidence': confidence,
        'rawText': rawText,
        'confirmationNeeded': confirmationNeeded,
        'confirmationQuestion': confirmationQuestion,
      };

  ParsedRequest copyWith({
    String? serviceType,
    String? location,
    String? date,
    String? time,
    String? urgency,
    String? budget,
    String? language,
    int? confidence,
    String? rawText,
    bool? confirmationNeeded,
    String? confirmationQuestion,
  }) {
    return ParsedRequest(
      serviceType: serviceType ?? this.serviceType,
      location: location ?? this.location,
      date: date ?? this.date,
      time: time ?? this.time,
      urgency: urgency ?? this.urgency,
      budget: budget ?? this.budget,
      language: language ?? this.language,
      confidence: confidence ?? this.confidence,
      rawText: rawText ?? this.rawText,
      confirmationNeeded: confirmationNeeded ?? this.confirmationNeeded,
      confirmationQuestion: confirmationQuestion ?? this.confirmationQuestion,
    );
  }
}

