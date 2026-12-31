import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({
    this.activities = const [],
    super.key,
  });

  final List<CommunityActivity> activities;

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final upcomingActivities = activities
        .where((activity) => !DateUtils.dateOnly(activity.date).isBefore(today))
        .toList()
      ..sort((first, second) => first.date.compareTo(second.date));
    final localizations = MaterialLocalizations.of(context);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeader(
            title: 'Dativa',
            subtitle: 'Your community calendar at a glance.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
              children: [
                AppSurfaceCard(
                  child: Row(
                    children: [
                      Icon(Icons.today_outlined, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('TODAY', style: Theme.of(context).textTheme.labelMedium),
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
                  const AppSurfaceCard(
                    child: AppEmptyState(
                      icon: Icons.event_available_outlined,
                      title: 'Nothing planned yet',
                      message: 'When someone adds a dated task, milestone, or community update, it will appear here.',
                    ),
                  )
                else
                  for (final activity in upcomingActivities) ...[
                    _ActivityCard(
                      key: ValueKey(activity.id),
                      activity: activity,
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.activity, super.key});

  final CommunityActivity activity;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = switch (activity.type) {
      ActivityType.task => Icons.check_circle_outline,
      ActivityType.milestone => Icons.flag_outlined,
      ActivityType.update => Icons.campaign_outlined,
    };

    return AppSurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: colors.secondaryContainer,
            foregroundColor: colors.onSecondaryContainer,
            child: Icon(icon),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(activity.type.label.toUpperCase(), style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(activity.title, style: Theme.of(context).textTheme.titleMedium),
                if (activity.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(activity.description, style: Theme.of(context).textTheme.bodyMedium),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  MaterialLocalizations.of(context).formatMediumDate(activity.date),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.primary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
