import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_responsive_content.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';
import 'widgets/community_activity_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    this.activities = const [],
    this.onToggleCompletion,
    this.onOpenActivities,
    super.key,
  });

  final List<CommunityActivity> activities;
  final Future<void> Function(CommunityActivity)? onToggleCompletion;
  final VoidCallback? onOpenActivities;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final upcomingActivities =
        activities
            .where(
              (activity) => !DateUtils.dateOnly(activity.date).isBefore(today),
            )
            .toList()
          ..sort((first, second) => first.date.compareTo(second.date));
    final localizations = MaterialLocalizations.of(context);

    return SafeArea(
      child: AppResponsiveContent(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppPageHeader(
              title: 'Dativa',
              subtitle: 'Your community calendar at a glance.',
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
                  AppSurfaceCard(
                    child: Row(
                      children: [
                        Icon(
                          Icons.today_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TODAY',
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                localizations.formatFullDate(DateTime.now()),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Upcoming activities',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Text(
                        '${upcomingActivities.length} upcoming',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (upcomingActivities.isEmpty)
                    AppSurfaceCard(
                      child: AppEmptyState(
                        icon: Icons.event_available_outlined,
                        title: 'Nothing planned yet',
                        message: 'Add a dated task, milestone, or update to start planning with your community.',
                        action: onOpenActivities == null
                            ? null
                            : FilledButton.icon(
                                onPressed: onOpenActivities,
                                icon: const Icon(Icons.add),
                                label: const Text('Go to activities'),
                              ),
                      ),
                    )
                  else
                    for (final activity in upcomingActivities) ...[
                      CommunityActivityCard(
                        key: ValueKey(activity.id),
                        activity: activity,
                        showStatus: true,
                        onToggleCompletion:
                            activity.isSample ||
                                activity.type == ActivityType.update ||
                                onToggleCompletion == null
                            ? null
                            : () => onToggleCompletion!(activity),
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
