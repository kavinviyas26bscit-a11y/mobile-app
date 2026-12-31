enum ActivityType { task, milestone, update }

extension ActivityTypePresentation on ActivityType {
  String get label => switch (this) {
        ActivityType.task => 'Task',
        ActivityType.milestone => 'Milestone',
        ActivityType.update => 'Update',
      };
}

class CommunityActivity {
  const CommunityActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;
  final DateTime date;
  final ActivityType type;
  final bool isCompleted;
}
