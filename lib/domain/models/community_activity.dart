import 'dated_activity.dart';
import 'milestone.dart';

enum ActivityType { task, milestone, update }

extension ActivityTypePresentation on ActivityType {
  String get label => switch (this) {
        ActivityType.task => 'Task',
        ActivityType.milestone => 'Milestone',
        ActivityType.update => 'Update',
      };
}

/// Compact UI projection used by the dashboard and activity browser.
class CommunityActivity {
  const CommunityActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.type,
    this.isCompleted = false,
    this.planId,
    this.isSample = false,
  });

  final String id;
  final String title;
  final String description;
  final DateTime date;
  final ActivityType type;
  final bool isCompleted;
  final String? planId;
  final bool isSample;

  factory CommunityActivity.fromDatedActivity(DatedActivity activity) => CommunityActivity(
        id: activity.id,
        title: activity.title,
        description: activity.description,
        date: activity.date,
        type: switch (activity.type) {
          DatedActivityType.task => ActivityType.task,
          DatedActivityType.update => ActivityType.update,
        },
        isCompleted: activity.isCompleted ?? false,
        planId: activity.planId,
      );

  factory CommunityActivity.fromMilestone(Milestone milestone) => CommunityActivity(
        id: milestone.id,
        title: milestone.title,
        description: milestone.description,
        date: milestone.date,
        type: ActivityType.milestone,
        isCompleted: milestone.isCompleted,
        planId: milestone.planId,
      );
}
