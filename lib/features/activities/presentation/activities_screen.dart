import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';
import '../../calendar/presentation/widgets/community_activity_card.dart';

enum _ActivityStatusFilter { all, open, completed }

enum _ActivityDateOrder { earliestFirst, latestFirst }

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({
    this.activities = const [],
    super.key,
  });

  final List<CommunityActivity> activities;

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  _ActivityStatusFilter _statusFilter = _ActivityStatusFilter.all;
  _ActivityDateOrder _dateOrder = _ActivityDateOrder.earliestFirst;

  @override
  Widget build(BuildContext context) {
    final activities = widget.activities.where(_matchesStatus).toList()
      ..sort((first, second) {
        final comparison = first.date.compareTo(second.date);
        return _dateOrder == _ActivityDateOrder.earliestFirst ? comparison : -comparison;
      });

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeader(
            title: 'Activities',
            subtitle: 'Browse tasks, milestones, and community updates.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
              children: [
                AppSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sort by date', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      SegmentedButton<_ActivityDateOrder>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: _ActivityDateOrder.earliestFirst,
                            label: Text('Earliest first'),
                            icon: Icon(Icons.arrow_downward),
                          ),
                          ButtonSegment(
                            value: _ActivityDateOrder.latestFirst,
                            label: Text('Latest first'),
                            icon: Icon(Icons.arrow_upward),
                          ),
                        ],
                        selected: {_dateOrder},
                        onSelectionChanged: (selection) {
                          setState(() => _dateOrder = selection.first);
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text('Completion status', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _statusChip('All', _ActivityStatusFilter.all),
                          _statusChip('Open', _ActivityStatusFilter.open),
                          _statusChip('Completed', _ActivityStatusFilter.completed),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Open and completed filters apply to tasks and milestones. Updates appear under All.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (activities.isEmpty)
                  const AppSurfaceCard(
                    child: AppEmptyState(
                      icon: Icons.filter_list_off,
                      title: 'No activities found',
                      message: 'Try another completion filter or check back after your community adds activities.',
                    ),
                  )
                else
                  for (final activity in activities) ...[
                    CommunityActivityCard(
                      key: ValueKey(activity.id),
                      activity: activity,
                      showStatus: true,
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

  bool _matchesStatus(CommunityActivity activity) {
    return switch (_statusFilter) {
      _ActivityStatusFilter.all => true,
      _ActivityStatusFilter.open => activity.type != ActivityType.update && !activity.isCompleted,
      _ActivityStatusFilter.completed => activity.type != ActivityType.update && activity.isCompleted,
    };
  }

  Widget _statusChip(String label, _ActivityStatusFilter filter) {
    return ChoiceChip(
      label: Text(label),
      selected: _statusFilter == filter,
      onSelected: (_) => setState(() => _statusFilter = filter),
    );
  }
}
