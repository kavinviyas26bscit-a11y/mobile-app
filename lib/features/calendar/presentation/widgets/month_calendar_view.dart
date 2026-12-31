import 'package:flutter/material.dart';

import '../../../../domain/models/community_activity.dart';
import '../../../../theme/app_tokens.dart';

class MonthCalendarView extends StatelessWidget {
  const MonthCalendarView({
    required this.month,
    required this.selectedDate,
    required this.activities,
    required this.minMonth,
    required this.maxMonth,
    required this.onMonthChanged,
    required this.onDateSelected,
    required this.onGoToToday,
    super.key,
  });

  final DateTime month;
  final DateTime selectedDate;
  final List<CommunityActivity> activities;
  final DateTime minMonth;
  final DateTime maxMonth;
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onGoToToday;

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final firstOfMonth = DateTime(month.year, month.month);
    final weekdayOffset = (firstOfMonth.weekday % 7 - localizations.firstDayOfWeekIndex + 7) % 7;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final cellCount = ((weekdayOffset + daysInMonth + 6) ~/ 7) * 7;
    final scheduledTypes = <int, Set<ActivityType>>{};
    for (final activity in activities) {
      if (activity.type == ActivityType.update) continue;
      final key = _dateKey(activity.date);
      scheduledTypes.putIfAbsent(key, () => <ActivityType>{}).add(activity.type);
    }

    final previousMonth = DateTime(month.year, month.month - 1);
    final nextMonth = DateTime(month.year, month.month + 1);
    final firstWeekday = localizations.firstDayOfWeekIndex;

    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous month',
              onPressed: firstOfMonth.isAfter(minMonth) ? () => onMonthChanged(previousMonth) : null,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                localizations.formatMonthYear(month),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
            TextButton(onPressed: onGoToToday, child: const Text('Today')),
            IconButton(
              tooltip: 'Next month',
              onPressed: firstOfMonth.isBefore(maxMonth) ? () => onMonthChanged(nextMonth) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: List.generate(7, (index) {
            final weekdayLabel = localizations.narrowWeekdays[(firstWeekday + index) % 7];
            return Expanded(
              child: Center(
                child: Text(weekdayLabel, style: Theme.of(context).textTheme.labelMedium),
              ),
            );
          }),
        ),
        const SizedBox(height: AppSpacing.xs),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cellCount,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, index) {
            final dayNumber = index - weekdayOffset + 1;
            if (dayNumber < 1 || dayNumber > daysInMonth) return const SizedBox.shrink();
            final date = DateTime(month.year, month.month, dayNumber);
            final isSelected = DateUtils.isSameDay(date, selectedDate);
            final isToday = DateUtils.isSameDay(date, DateTime.now());
            final types = scheduledTypes[_dateKey(date)] ?? const <ActivityType>{};
            final hasTasks = types.contains(ActivityType.task);
            final hasMilestones = types.contains(ActivityType.milestone);
            final dateLabel = localizations.formatFullDate(date);
            final itemCount = (hasTasks ? 1 : 0) + (hasMilestones ? 1 : 0);

            return Semantics(
              button: true,
              selected: isSelected,
              label: itemCount == 0 ? dateLabel : '$dateLabel, scheduled items',
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => onDateSelected(date),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isSelected ? colors.primary : Colors.transparent,
                      shape: BoxShape.circle,
                      border: isToday && !isSelected ? Border.all(color: colors.primary) : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNumber',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: isSelected ? colors.onPrimary : colors.onSurface,
                                fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 3),
                        SizedBox(
                          height: 5,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (hasTasks) _ActivityDot(color: isSelected ? colors.onPrimary : colors.primary),
                              if (hasMilestones)
                                _ActivityDot(color: isSelected ? colors.onPrimary : colors.tertiary),
                              if (itemCount == 0) const SizedBox(width: 5),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.xs,
          alignment: WrapAlignment.center,
          children: [
            _LegendItem(color: colors.primary, label: 'Task'),
            _LegendItem(color: colors.tertiary, label: 'Milestone'),
          ],
        ),
      ],
    );
  }

  int _dateKey(DateTime date) => date.year * 10000 + date.month * 100 + date.day;
}

class _ActivityDot extends StatelessWidget {
  const _ActivityDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1),
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: const SizedBox(width: 4, height: 4),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _ActivityDot(color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}
