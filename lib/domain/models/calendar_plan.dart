class CalendarPlan {
  const CalendarPlan({
    required this.id,
    required this.title,
    required this.startDate,
    this.description = '',
    this.endDate,
    required this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String description;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory CalendarPlan.fromJson(Map<String, Object?> json) => CalendarPlan(
        id: json['id'] as String,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: _parseOptionalDate(json['endDate']),
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: _parseOptionalDate(json['updatedAt']),
      );
}

DateTime? _parseOptionalDate(Object? value) => value == null ? null : DateTime.parse(value as String);
