import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_responsive_content.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/calendar_plan.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';
import 'activity_editor_dialog.dart';
import '../../calendar/presentation/widgets/community_activity_card.dart';

enum _ActivityStatusFilter { all, incomplete, completed }

enum _ActivityDateOrder { earliestFirst, latestFirst }

class ActivitiesScreen extends StatefulWidget {
  const ActivitiesScreen({
    this.activities = const [],
    this.plans = const [],
    this.hasSampleContent = false,
    this.onClearSampleContent,
    required this.onSaveActivity,
    required this.onSavePlan,
    required this.onDeleteActivity,
    required this.onDeletePlan,
    required this.onToggleCompletion,
    super.key,
  });

  final List<CommunityActivity> activities;
  final List<CalendarPlan> plans;
  final bool hasSampleContent;
  final VoidCallback? onClearSampleContent;
  final Future<void> Function(ActivityDraft draft) onSaveActivity;
  final Future<void> Function(PlanDraft draft) onSavePlan;
  final Future<void> Function(CommunityActivity activity) onDeleteActivity;
  final Future<void> Function(String planId) onDeletePlan;
  final Future<void> Function(CommunityActivity activity) onToggleCompletion;

  @override
  State<ActivitiesScreen> createState() => _ActivitiesScreenState();
}

class _ActivitiesScreenState extends State<ActivitiesScreen> {
  final TextEditingController _searchController = TextEditingController();
  _ActivityStatusFilter _statusFilter = _ActivityStatusFilter.all;
  _ActivityDateOrder _dateOrder = _ActivityDateOrder.earliestFirst;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final activities =
        widget.activities
            .where(_matchesStatus)
            .where(
              (activity) =>
                  _matchesQuery(activity.title, activity.description, query),
            )
            .toList()
          ..sort((first, second) {
            final comparison = first.date.compareTo(second.date);
            return _dateOrder == _ActivityDateOrder.earliestFirst
                ? comparison
                : -comparison;
          });
    final plans = widget.plans
        .where((plan) => _matchesQuery(plan.title, plan.description, query))
        .toList(growable: false);

    return SafeArea(
      child: AppResponsiveContent(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppPageHeader(
              title: 'Activities',
              subtitle: 'Browse tasks, milestones, and community updates.',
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
                  if (widget.hasSampleContent) ...[
                    AppSurfaceCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.science_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Development samples',
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'These examples are temporary and are not saved with your community content.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                OutlinedButton.icon(
                                  onPressed: widget.onClearSampleContent,
                                  icon: const Icon(Icons.delete_outline),
                                  label: const Text('Clear sample content'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      FilledButton.icon(
                        onPressed: _addActivity,
                        icon: const Icon(Icons.add),
                        label: const Text('Add activity'),
                      ),
                      OutlinedButton.icon(
                        onPressed: _addPlan,
                        icon: const Icon(Icons.event_note_outlined),
                        label: const Text('New plan'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: 'Search plans and activities',
                      hintText: 'Type a title or description',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                    textInputAction: TextInputAction.search,
                  ),
                  if (plans.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Plans',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final plan in plans) ...[
                      _PlanCard(
                        plan: plan,
                        onEdit: () => _editPlan(plan),
                        onDelete: () => _deletePlan(plan),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                  const SizedBox(height: AppSpacing.md),
                  AppSurfaceCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sort by date',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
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
                        Text(
                          'Completion status',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            _statusChip('All', _ActivityStatusFilter.all),
                            _statusChip(
                              'Incomplete',
                              _ActivityStatusFilter.incomplete,
                            ),
                            _statusChip(
                              'Completed',
                              _ActivityStatusFilter.completed,
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Completion filters apply to tasks and milestones. Updates appear under All.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  if (activities.isEmpty)
                    AppSurfaceCard(
                      child: AppEmptyState(
                        icon: query.isEmpty
                            ? Icons.filter_list_off
                            : Icons.search_off,
                        title: query.isNotEmpty
                            ? 'No matching activities'
                            : _statusFilter == _ActivityStatusFilter.all
                            ? 'No activities yet'
                            : 'No matches found',
                        message: query.isNotEmpty
                            ? 'Try another title or description, or clear your search.'
                            : _statusFilter == _ActivityStatusFilter.all
                            ? 'Create a task, milestone, or update to start your community list.'
                            : 'Try All to see every activity, or add something new.',
                        action: query.isNotEmpty
                            ? OutlinedButton.icon(
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.clear),
                                label: const Text('Clear search'),
                              )
                            : FilledButton.icon(
                                onPressed: _addActivity,
                                icon: const Icon(Icons.add),
                                label: const Text('Add activity'),
                              ),
                      ),
                    )
                  else
                    for (final activity in activities) ...[
                      CommunityActivityCard(
                        key: ValueKey(activity.id),
                        activity: activity,
                        showStatus: true,
                        onToggleCompletion:
                            activity.isSample ||
                                activity.type == ActivityType.update
                            ? null
                            : () => _toggleCompletion(activity),
                        onEdit: activity.isSample
                            ? null
                            : () => _editActivity(activity),
                        onDelete: activity.isSample
                            ? null
                            : () => _deleteActivity(activity),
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

  bool _matchesStatus(CommunityActivity activity) {
    return switch (_statusFilter) {
      _ActivityStatusFilter.all => true,
      _ActivityStatusFilter.incomplete =>
        activity.type != ActivityType.update && !activity.isCompleted,
      _ActivityStatusFilter.completed =>
        activity.type != ActivityType.update && activity.isCompleted,
    };
  }

  bool _matchesQuery(String title, String description, String query) {
    if (query.isEmpty) return true;
    return title.toLowerCase().contains(query) ||
        description.toLowerCase().contains(query);
  }

  Widget _statusChip(String label, _ActivityStatusFilter filter) {
    return ChoiceChip(
      label: Text(label),
      selected: _statusFilter == filter,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      onSelected: (_) => setState(() => _statusFilter = filter),
    );
  }

  Future<void> _addActivity() async {
    final draft = await showActivityEditorDialog(context, plans: widget.plans);
    if (draft == null || !mounted) return;
    try {
      await widget.onSaveActivity(draft);
    } catch (_) {
      _showSaveError();
    }
  }

  Future<void> _editActivity(CommunityActivity activity) async {
    final draft = await showActivityEditorDialog(
      context,
      plans: widget.plans,
      activity: activity,
    );
    if (draft == null || !mounted) return;
    try {
      await widget.onSaveActivity(draft);
    } catch (_) {
      _showSaveError();
    }
  }

  Future<void> _addPlan() async {
    final draft = await showPlanEditorDialog(context);
    if (draft == null || !mounted) return;
    try {
      await widget.onSavePlan(draft);
    } catch (_) {
      _showSaveError();
    }
  }

  Future<void> _editPlan(CalendarPlan plan) async {
    final draft = await showPlanEditorDialog(context, plan: plan);
    if (draft == null || !mounted) return;
    try {
      await widget.onSavePlan(draft);
    } catch (_) {
      _showSaveError();
    }
  }

  Future<void> _deleteActivity(CommunityActivity activity) async {
    final confirmed = await _confirmDelete(
      title: 'Delete activity?',
      message:
          '"${activity.title}" will be removed from your calendar permanently.',
    );
    if (!confirmed || !mounted) return;
    try {
      await widget.onDeleteActivity(activity);
    } catch (_) {
      _showSaveError();
    }
  }

  Future<void> _deletePlan(CalendarPlan plan) async {
    final confirmed = await _confirmDelete(
      title: 'Delete plan?',
      message:
          '"${plan.title}" will be removed. Its activities and milestones will stay in your calendar, unlinked from this plan.',
    );
    if (!confirmed || !mounted) return;
    try {
      await widget.onDeletePlan(plan.id);
    } catch (_) {
      _showSaveError();
    }
  }

  Future<bool> _confirmDelete({
    required String title,
    required String message,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton.tonal(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _toggleCompletion(CommunityActivity activity) async {
    try {
      await widget.onToggleCompletion(activity);
    } catch (_) {
      _showSaveError();
    }
  }

  void _showSaveError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Could not save this change on the device.'),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.onEdit,
    required this.onDelete,
  });

  final CalendarPlan plan;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dates = MaterialLocalizations.of(context);
    final dateLabel = plan.endDate == null
        ? dates.formatMediumDate(plan.startDate)
        : '${dates.formatMediumDate(plan.startDate)} - ${dates.formatMediumDate(plan.endDate!)}';

    return AppSurfaceCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (plan.description.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    plan.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(dateLabel, style: Theme.of(context).textTheme.labelMedium),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit plan',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete plan',
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}
