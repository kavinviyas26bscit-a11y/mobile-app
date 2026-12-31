import 'package:flutter/material.dart';

import '../../../domain/models/calendar_plan.dart';
import '../../../domain/models/community_activity.dart';
import '../../../theme/app_tokens.dart';

class ActivityDraft {
  const ActivityDraft({
    required this.title,
    required this.description,
    required this.date,
    required this.type,
    this.planId,
  });

  final String title;
  final String description;
  final DateTime date;
  final ActivityType type;
  final String? planId;
}

class PlanDraft {
  const PlanDraft({
    required this.title,
    required this.description,
    required this.startDate,
    this.endDate,
  });

  final String title;
  final String description;
  final DateTime startDate;
  final DateTime? endDate;
}

Future<ActivityDraft?> showActivityEditorDialog(
  BuildContext context, {
  required List<CalendarPlan> plans,
}) {
  return showDialog<ActivityDraft?>(
    context: context,
    builder: (context) => _ActivityEditorDialog(plans: plans),
  );
}

Future<PlanDraft?> showPlanEditorDialog(BuildContext context) {
  return showDialog<PlanDraft?>(
    context: context,
    builder: (context) => const _PlanEditorDialog(),
  );
}

class _ActivityEditorDialog extends StatefulWidget {
  const _ActivityEditorDialog({required this.plans});

  final List<CalendarPlan> plans;

  @override
  State<_ActivityEditorDialog> createState() => _ActivityEditorDialogState();
}

class _ActivityEditorDialogState extends State<_ActivityEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  ActivityType _type = ActivityType.task;
  DateTime _date = DateUtils.dateOnly(DateTime.now());
  String _planId = '';

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    return AlertDialog(
      title: const Text('Create dated activity'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Title'),
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter a title' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Optional details'),
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ActivityType>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Activity type'),
                items: ActivityType.values
                    .map((type) => DropdownMenuItem(value: type, child: Text(type.label)))
                    .toList(),
                onChanged: (type) {
                  if (type != null) setState(() => _type = type);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _chooseDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text('Date: ${localizations.formatMediumDate(_date)}'),
                ),
              ),
              if (widget.plans.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  value: _planId,
                  decoration: const InputDecoration(labelText: 'Plan'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('No plan')),
                    ...widget.plans.map(
                      (plan) => DropdownMenuItem(value: plan.id, child: Text(plan.title)),
                    ),
                  ],
                  onChanged: (planId) => setState(() => _planId = planId ?? ''),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }

  Future<void> _chooseDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(today.year - 5, 1),
      lastDate: DateTime(today.year + 5, 12, 31),
    );
    if (selected != null && mounted) setState(() => _date = DateUtils.dateOnly(selected));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      ActivityDraft(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        date: _date,
        type: _type,
        planId: _planId.isEmpty ? null : _planId,
      ),
    );
  }
}

class _PlanEditorDialog extends StatefulWidget {
  const _PlanEditorDialog();

  @override
  State<_PlanEditorDialog> createState() => _PlanEditorDialogState();
}

class _PlanEditorDialogState extends State<_PlanEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime _startDate = DateUtils.dateOnly(DateTime.now());
  DateTime? _endDate;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create plan'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                autofocus: true,
                decoration: const InputDecoration(labelText: 'Plan title'),
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter a plan name' : null,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description (optional)'),
                minLines: 2,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Plan dates', style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _chooseStartDate,
                      icon: const Icon(Icons.event_outlined),
                      label: Text('Starts ${MaterialLocalizations.of(context).formatMediumDate(_startDate)}'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_endDate == null)
                    TextButton.icon(
                      onPressed: _chooseEndDate,
                      icon: const Icon(Icons.event_available_outlined),
                      label: const Text('Add an end date (optional)'),
                    )
                  else
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _chooseEndDate,
                            icon: const Icon(Icons.event_available_outlined),
                            label: Text('Ends ${MaterialLocalizations.of(context).formatMediumDate(_endDate!)}'),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove end date',
                          onPressed: () => setState(() => _endDate = null),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save plan')),
      ],
    );
  }

  Future<void> _chooseStartDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(today.year - 5, 1),
      lastDate: DateTime(today.year + 5, 12, 31),
    );
    if (selected != null && mounted) {
      setState(() {
        _startDate = DateUtils.dateOnly(selected);
        if (_endDate != null && _endDate!.isBefore(_startDate)) _endDate = null;
      });
    }
  }

  Future<void> _chooseEndDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _endDate ?? _startDate,
      firstDate: _startDate,
      lastDate: DateTime(_startDate.year + 5, 12, 31),
    );
    if (selected != null && mounted) setState(() => _endDate = DateUtils.dateOnly(selected));
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop(
      context,
      PlanDraft(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startDate: _startDate,
        endDate: _endDate,
      ),
    );
  }
}
