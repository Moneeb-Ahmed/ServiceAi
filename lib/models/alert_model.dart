class AlertModel {
  final String? id;
  final String title;
  final String subtitle;
  final String time;
  final String type; // 'success', 'warning', 'info'
  final bool isNew;
  final DateTime createdAt;

  AlertModel({
    this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.type,
    this.isNew = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  AlertModel copyWith({
    String? id,
    String? title,
    String? subtitle,
    String? time,
    String? type,
    bool? isNew,
    DateTime? createdAt,
  }) {
    return AlertModel(
      id: id ?? this.id,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      time: time ?? this.time,
      type: type ?? this.type,
      isNew: isNew ?? this.isNew,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory AlertModel.fromJson(Map<String, dynamic> json) => AlertModel(
        id: json['id'] as String?,
        title: json['title'] ?? '',
        subtitle: json['subtitle'] ?? '',
        time: json['time'] ?? '',
        type: json['type'] ?? 'info',
        isNew: json['is_new'] ?? json['isNew'] ?? false,
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'].toString()) ?? DateTime.now()
            : json['createdAt'] != null
                ? DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now()
                : DateTime.now(),
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'title': title,
        'subtitle': subtitle,
        'time': time,
        'type': type,
        'is_new': isNew,
        'created_at': createdAt.toIso8601String(),
      };
}
