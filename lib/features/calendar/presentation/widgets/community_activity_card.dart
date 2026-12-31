import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_surface_card.dart';
import '../../../../domain/models/community_activity.dart';
import '../../../../theme/app_tokens.dart';
import '../../../activities/presentation/activity_details_sheet.dart';

enum _ActivityCardAction { edit, delete }

class CommunityActivityCard extends StatelessWidget {
  const CommunityActivityCard({
    required this.activity,
    this.showDate = true,
    this.showStatus = false,
    this.onToggleCompletion,
    this.onEdit,
    this.onDelete,
    super.key,
  });

  final CommunityActivity activity;
  final bool showDate;
  final bool showStatus;
  final Future<void> Function()? onToggleCompletion;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final icon = switch (activity.type) {
      ActivityType.task => Icons.check_circle_outline,
      ActivityType.milestone => Icons.flag_outlined,
      ActivityType.update => Icons.campaign_outlined,
    };

    return AppSurfaceCard(
      onTap: () => showActivityDetails(context, activity),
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
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        activity.isSample
                            ? 'SAMPLE · ${activity.type.label.toUpperCase()}'
                            : activity.type.label.toUpperCase(),
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ),
                    if (onEdit != null || onDelete != null)
                      PopupMenuButton<_ActivityCardAction>(
                        tooltip: 'Activity actions',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                        onSelected: (action) {
                          switch (action) {
                            case _ActivityCardAction.edit:
                              onEdit?.call();
                              break;
                            case _ActivityCardAction.delete:
                              onDelete?.call();
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          if (onEdit != null)
                            const PopupMenuItem(
                              value: _ActivityCardAction.edit,
                              child: Text('Edit'),
                            ),
                          if (onDelete != null)
                            const PopupMenuItem(
                              value: _ActivityCardAction.delete,
                              child: Text('Delete'),
                            ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  activity.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (activity.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    activity.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                if (showDate) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    MaterialLocalizations.of(context)
                        .formatMediumDate(activity.date),
                    style: Theme.of(context).textTheme.labelMedium
                        ?.copyWith(color: colors.primary),
                  ),
                ],
                if (showStatus && activity.type != ActivityType.update) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Text(
                        activity.isCompleted ? 'Completed' : 'Incomplete',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(
                              color: activity.isCompleted
                                  ? colors.primary
                                  : colors.onSurfaceVariant,
                            ),
                      ),
                      const Spacer(),
                      if (onToggleCompletion != null)
                        IconButton(
                          tooltip: activity.isCompleted
                              ? 'Mark as incomplete'
                              : 'Mark as complete',
                          onPressed: onToggleCompletion == null
                              ? null
                              : () => _toggleCompletion(context),
                          icon: Icon(
                            activity.isCompleted
                                ? Icons.undo_outlined
                                : Icons.check,
                          ),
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

  Future<void> _toggleCompletion(BuildContext context) async {
    try {
      await onToggleCompletion?.call();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save this change on the device.'),
        ),
      );
    }
  }
}
