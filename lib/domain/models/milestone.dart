class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.date,
    required this.createdAt,
    this.planId,
    this.description = '',
    this.isCompleted = false,
    this.updatedAt,
  });

  final String id;
  final String? planId;
  final String title;
  final String description;
  final DateTime date;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'planId': planId,
        'title': title,
        'description': description,
        'date': date.toIso8601String(),
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory Milestone.fromJson(Map<String, Object?> json) => Milestone(
        id: json['id'] as String,
        planId: json['planId'] as String?,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        date: DateTime.parse(json['date'] as String),
        isCompleted: json['isCompleted'] as bool? ?? false,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: _parseOptionalDate(json['updatedAt']),
      );
}

DateTime? _parseOptionalDate(Object? value) => value == null ? null : DateTime.parse(value as String);
