import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_responsive_content.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';
import 'widgets/community_activity_card.dart';
import 'widgets/month_calendar_view.dart';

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
  late DateTime _selectedDate;
  late DateTime _visibleMonth;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateUtils.dateOnly(DateTime.now());
    _visibleMonth = DateTime(_selectedDate.year, _selectedDate.month);
  }

  @override
  Widget build(BuildContext context) {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedActivities = widget.activities.where((activity) {
      final isDatedItem =
          activity.type == ActivityType.task ||
          activity.type == ActivityType.milestone;
      return isDatedItem && DateUtils.isSameDay(activity.date, _selectedDate);
    }).toList()..sort((first, second) => first.date.compareTo(second.date));
    final selectedDateLabel = MaterialLocalizations.of(context)
        .formatMediumDate(_selectedDate);

    return SafeArea(
      child: AppResponsiveContent(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppPageHeader(
              title: 'Community calendar',
              subtitle: 'Choose a date to see its tasks and milestones.',
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  0,
                  AppSpacing.sm,
                  0,
                  AppSpacing.lg,
                ),
                children: [
                  AppResponsiveContent(
                    maxWidth: 560,
                    child: AppSurfaceCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm,
                      ),
                      child: MonthCalendarView(
                        month: _visibleMonth,
                        selectedDate: _selectedDate,
                        activities: widget.activities,
                        minMonth: DateTime(today.year - 5, today.month),
                        maxMonth: DateTime(today.year + 5, today.month),
                        onMonthChanged: _changeMonth,
                        onDateSelected: _selectDate,
                        onGoToToday: _goToToday,
                      ),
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
                        message:
                            'No tasks or milestones are scheduled for $selectedDateLabel. Try another date or add an activity.',
                        action: widget.onOpenActivities == null
                            ? null
                            : FilledButton.icon(
                                onPressed: widget.onOpenActivities,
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
                        onToggleCompletion:
                            activity.isSample ||
                                widget.onToggleCompletion == null
                            ? null
                            : () => widget.onToggleCompletion!(activity),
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

  void _changeMonth(DateTime month) {
    final lastDayOfMonth = DateTime(month.year, month.month + 1, 0).day;
    final selectedDay = _selectedDate.day > lastDayOfMonth
        ? lastDayOfMonth
        : _selectedDate.day;
    setState(() {
      _visibleMonth = DateTime(month.year, month.month);
      _selectedDate = DateTime(month.year, month.month, selectedDay);
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
      _visibleMonth = DateTime(date.year, date.month);
    });
  }

  void _goToToday() {
    final today = DateUtils.dateOnly(DateTime.now());
    setState(() {
      _selectedDate = today;
      _visibleMonth = DateTime(today.year, today.month);
    });
  }
}
