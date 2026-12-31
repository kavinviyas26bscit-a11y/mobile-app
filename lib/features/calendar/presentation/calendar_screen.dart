import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';
import 'widgets/community_activity_card.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({
    this.activities = const [],
    this.onToggleCompletion,
    this.onOpenActivities,
    super.key,
  });

  final List<CommunityActivity> activities;
  final Future<void> Function(CommunityActivity)? onToggleCompletion;
  final VoidCallback? onOpenActivities;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedActivities = widget.activities
        .where((activity) {
          final isDatedItem = activity.type == ActivityType.task || activity.type == ActivityType.milestone;
          return isDatedItem && DateUtils.isSameDay(activity.date, _selectedDate);
        })
        .toList()
      ..sort((first, second) => first.date.compareTo(second.date));
    final selectedDateLabel = MaterialLocalizations.of(context).formatMediumDate(_selectedDate);

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeader(
            title: 'Community calendar',
            subtitle: 'Choose a date to see its tasks and milestones.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
              children: [
                AppSurfaceCard(
                  child: CalendarDatePicker(
                    initialDate: _selectedDate,
                    currentDate: today,
                    firstDate: DateTime(today.year - 5, 1),
                    lastDate: DateTime(today.year + 5, 12, 31),
                    onDateChanged: (date) => setState(() => _selectedDate = DateUtils.dateOnly(date)),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        selectedDateLabel,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Text(
                      '${selectedActivities.length} scheduled',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (selectedActivities.isEmpty)
                  AppSurfaceCard(
                    child: AppEmptyState(
                      icon: Icons.event_busy_outlined,
                      title: 'Nothing scheduled',
                      message: 'No tasks or milestones are scheduled for $selectedDateLabel. Try another date or add an activity.',
                      action: onOpenActivities == null
                          ? null
                          : FilledButton.icon(
                              onPressed: onOpenActivities,
                              icon: const Icon(Icons.add),
                              label: const Text('Add activity'),
                            ),
                    ),
                  )
                else
                  for (final activity in selectedActivities) ...[
                    CommunityActivityCard(
                      key: ValueKey(activity.id),
                      activity: activity,
                      showDate: false,
                      showStatus: true,
                      onToggleCompletion: onToggleCompletion == null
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
    );
  }
}
