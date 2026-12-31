import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_responsive_content.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';
import '../../calendar/presentation/widgets/community_activity_card.dart';

class MilestonesScreen extends StatelessWidget {
  const MilestonesScreen({
    this.activities = const [],
    this.onOpenActivities,
    this.onToggleCompletion,
    super.key,
  });

  final List<CommunityActivity> activities;
  final VoidCallback? onOpenActivities;
  final Future<void> Function(CommunityActivity)? onToggleCompletion;

  @override
  Widget build(BuildContext context) {
    final milestones =
        activities
            .where((activity) => activity.type == ActivityType.milestone)
            .toList()
          ..sort((first, second) => first.date.compareTo(second.date));

    return SafeArea(
      child: AppResponsiveContent(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppPageHeader(
              title: 'Milestones',
              subtitle: 'Celebrate progress together.',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                children: [
                  if (milestones.isEmpty)
                    AppSurfaceCard(
                      child: AppEmptyState(
                        icon: Icons.flag_outlined,
                        title: 'No milestones yet',
                        message: 'Create a milestone from Activities to add a goal or achievement to your community calendar.',
                        action: onOpenActivities == null
                            ? null
                            : FilledButton.icon(
                                onPressed: onOpenActivities,
                                icon: const Icon(Icons.add),
                                label: const Text('Create a milestone'),
                              ),
                      ),
                    )
                  else
                    for (final milestone in milestones) ...[
                      CommunityActivityCard(
                        key: ValueKey(milestone.id),
                        activity: milestone,
                        showStatus: true,
                        onToggleCompletion:
                            milestone.isSample || onToggleCompletion == null
                            ? null
                            : () => onToggleCompletion!(milestone),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
