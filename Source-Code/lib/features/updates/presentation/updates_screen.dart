import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_responsive_content.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';
import '../../calendar/presentation/widgets/community_activity_card.dart';

class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({
    this.activities = const [],
    this.onOpenActivities,
    super.key,
  });

  final List<CommunityActivity> activities;
  final VoidCallback? onOpenActivities;

  @override
  Widget build(BuildContext context) {
    final updates =
        activities
            .where((activity) => activity.type == ActivityType.update)
            .toList()
          ..sort((first, second) => second.date.compareTo(first.date));

    return SafeArea(
      child: AppResponsiveContent(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppPageHeader(
              title: 'Updates',
              subtitle: 'News and notes from your community.',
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
                  if (updates.isEmpty)
                    AppSurfaceCard(
                      child: AppEmptyState(
                        icon: Icons.dynamic_feed_outlined,
                        title: 'No updates yet',
                        message: 'Add a dated update from Activities to share news with your community.',
                        action: onOpenActivities == null
                            ? null
                            : FilledButton.icon(
                                onPressed: onOpenActivities,
                                icon: const Icon(Icons.add),
                                label: const Text('Create an update'),
                              ),
                      ),
                    )
                  else
                    for (final update in updates) ...[
                      CommunityActivityCard(
                        key: ValueKey(update.id),
                        activity: update,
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
