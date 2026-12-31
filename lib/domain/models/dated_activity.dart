enum DatedActivityType { task, update }

/// A task has `isCompleted` set; an update keeps it null.
class DatedActivity {
  const DatedActivity({
    required this.id,
    required this.title,
    required this.date,
    required this.type,
    required this.createdAt,
    this.planId,
    this.description = '',
    this.isCompleted,
    this.updatedAt,
  }) : assert(
          type == DatedActivityType.update ? isCompleted == null : isCompleted != null,
        );

  final String id;
  final String? planId;
  final String title;
  final String description;
  final DateTime date;
  final DatedActivityType type;
  final bool? isCompleted;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() => {
        'id': id,
        'planId': planId,
        'title': title,
        'description': description,
        'date': date.toIso8601String(),
        'type': type.name,
        'isCompleted': isCompleted,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory DatedActivity.fromJson(Map<String, Object?> json) => DatedActivity(
        id: json['id'] as String,
        planId: json['planId'] as String?,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        date: DateTime.parse(json['date'] as String),
        type: DatedActivityType.values.byName(json['type'] as String),
        isCompleted: json['isCompleted'] as bool?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: _parseOptionalDate(json['updatedAt']),
      );
}

DateTime? _parseOptionalDate(Object? value) => value == null ? null : DateTime.parse(value as String);
