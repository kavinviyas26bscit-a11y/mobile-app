import 'package:flutter/material.dart';

import '../../../../core/widgets/app_surface_card.dart';
import '../../../../domain/models/community_activity.dart';
import '../../../../theme/app_tokens.dart';

class CommunityActivityCard extends StatelessWidget {
  const CommunityActivityCard({
    required this.activity,
    this.showDate = true,
    this.showStatus = false,
    this.onToggleCompletion,
    super.key,
  });

  final CommunityActivity activity;
  final bool showDate;
  final bool showStatus;
  final VoidCallback? onToggleCompletion;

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
                if (showDate) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    MaterialLocalizations.of(context).formatMediumDate(activity.date),
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colors.primary),
                  ),
                ],
                if (showStatus && activity.type != ActivityType.update) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        activity.isCompleted ? 'Completed' : 'Open',
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                              color: activity.isCompleted ? colors.primary : colors.onSurfaceVariant,
                            ),
                      ),
                      const Spacer(),
                      if (onToggleCompletion != null)
                        IconButton(
                          tooltip: activity.isCompleted ? 'Mark as open' : 'Mark as completed',
                          visualDensity: VisualDensity.compact,
                          onPressed: onToggleCompletion,
                          icon: Icon(activity.isCompleted ? Icons.undo_outlined : Icons.check),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
