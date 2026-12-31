import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../domain/models/calendar_plan.dart';
import '../../domain/models/community_activity.dart';
import '../../domain/models/dated_activity.dart';
import '../../domain/models/milestone.dart';
import 'dativa_repository.dart';

class DativaStore extends ChangeNotifier {
  DativaStore({this._repository = const DativaRepository()});

  final DativaRepository _repository;
  final Random _random = Random();
  List<CalendarPlan> _plans = [];
  List<DatedActivity> _datedActivities = [];
  List<Milestone> _milestones = [];
  List<CommunityActivity> _sampleActivities = _makeSampleActivities();
  bool _isLoaded = false;
  String? _loadError;

  List<CalendarPlan> get plans => List.unmodifiable(_plans);
  bool get isLoaded => _isLoaded;
  String? get loadError => _loadError;

  List<CommunityActivity> get activities => [
    ..._datedActivities.map(CommunityActivity.fromDatedActivity),
    ..._milestones.map(CommunityActivity.fromMilestone),
    ..._sampleActivities,
  ]..sort((first, second) => first.date.compareTo(second.date));

  bool get hasSampleActivities => _sampleActivities.isNotEmpty;

  void clearSampleActivities() {
    if (_sampleActivities.isEmpty) return;
    _sampleActivities = [];
    notifyListeners();
  }

  Future<void> load() async {
    _isLoaded = false;
    notifyListeners();
    try {
      _plans = await _repository.loadPlans();
      _datedActivities = await _repository.loadActivities();
      _milestones = await _repository.loadMilestones();
      _loadError = null;
    } catch (error) {
      _loadError = error.toString();
    } finally {
      _isLoaded = true;
      notifyListeners();
    }
  }

  Future<void> addPlan({
    required String title,
    required String description,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    final now = DateTime.now();
    final plan = CalendarPlan(
      id: _newId('plan'),
      title: title,
      description: description,
      startDate: startDate,
      endDate: endDate,
      createdAt: now,
    );
    final next = [..._plans, plan];
    await _repository.savePlans(next);
    _plans = next;
    notifyListeners();
  }

  Future<void> updatePlan({
    required String id,
    required String title,
    required String description,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    final index = _plans.indexWhere((plan) => plan.id == id);
    if (index == -1) return;
    final current = _plans[index];
    final next = [..._plans];
    next[index] = CalendarPlan(
      id: current.id,
      title: title,
      description: description,
      startDate: startDate,
      endDate: endDate,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
    );
    await _repository.savePlans(next);
    _plans = next;
    notifyListeners();
  }

  Future<void> deletePlan(String id) async {
    final nextPlans = _plans.where((plan) => plan.id != id).toList();
    if (nextPlans.length == _plans.length) return;
    final nextActivities = _datedActivities
        .map(
          (activity) => activity.planId == id
              ? DatedActivity(
                  id: activity.id,
                  title: activity.title,
                  description: activity.description,
                  date: activity.date,
                  type: activity.type,
                  isCompleted: activity.isCompleted,
                  createdAt: activity.createdAt,
                  updatedAt: DateTime.now(),
                )
              : activity,
        )
        .toList();
    final nextMilestones = _milestones
        .map(
          (milestone) => milestone.planId == id
              ? Milestone(
                  id: milestone.id,
                  title: milestone.title,
                  description: milestone.description,
                  date: milestone.date,
                  isCompleted: milestone.isCompleted,
                  createdAt: milestone.createdAt,
                  updatedAt: DateTime.now(),
                )
              : milestone,
        )
        .toList();
    await _repository.saveActivities(nextActivities);
    await _repository.saveMilestones(nextMilestones);
    await _repository.savePlans(nextPlans);
    _datedActivities = nextActivities;
    _milestones = nextMilestones;
    _plans = nextPlans;
    notifyListeners();
  }

  Future<void> addDatedActivity({
    required String title,
    required String description,
    required DateTime date,
    required DatedActivityType type,
    String? planId,
  }) async {
    final now = DateTime.now();
    final activity = DatedActivity(
      id: _newId('activity'),
      planId: planId,
      title: title,
      description: description,
      date: date,
      type: type,
      isCompleted: type == DatedActivityType.task ? false : null,
      createdAt: now,
    );
    final next = [..._datedActivities, activity];
    await _repository.saveActivities(next);
    _datedActivities = next;
    notifyListeners();
  }

  Future<void> updateDatedActivity({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required String? planId,
  }) async {
    final index = _datedActivities.indexWhere((activity) => activity.id == id);
    if (index == -1) return;
    final current = _datedActivities[index];
    final next = [..._datedActivities];
    next[index] = DatedActivity(
      id: current.id,
      planId: planId,
      title: title,
      description: description,
      date: date,
      type: current.type,
      isCompleted: current.isCompleted,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
    );
    await _repository.saveActivities(next);
    _datedActivities = next;
    notifyListeners();
  }

  Future<void> addMilestone({
    required String title,
    required String description,
    required DateTime date,
    String? planId,
  }) async {
    final now = DateTime.now();
    final milestone = Milestone(
      id: _newId('milestone'),
      planId: planId,
      title: title,
      description: description,
      date: date,
      createdAt: now,
    );
    final next = [..._milestones, milestone];
    await _repository.saveMilestones(next);
    _milestones = next;
    notifyListeners();
  }

  Future<void> updateMilestone({
    required String id,
    required String title,
    required String description,
    required DateTime date,
    required String? planId,
  }) async {
    final index = _milestones.indexWhere((milestone) => milestone.id == id);
    if (index == -1) return;
    final current = _milestones[index];
    final next = [..._milestones];
    next[index] = Milestone(
      id: current.id,
      planId: planId,
      title: title,
      description: description,
      date: date,
      isCompleted: current.isCompleted,
      createdAt: current.createdAt,
      updatedAt: DateTime.now(),
    );
    await _repository.saveMilestones(next);
    _milestones = next;
    notifyListeners();
  }

  Future<void> deleteActivity(CommunityActivity activity) async {
    if (activity.type == ActivityType.milestone) {
      final next = _milestones.where((item) => item.id != activity.id).toList();
      if (next.length == _milestones.length) return;
      await _repository.saveMilestones(next);
      _milestones = next;
    } else {
      final next = _datedActivities
          .where((item) => item.id != activity.id)
          .toList();
      if (next.length == _datedActivities.length) return;
      await _repository.saveActivities(next);
      _datedActivities = next;
    }
    notifyListeners();
  }

  Future<void> toggleCompletion(CommunityActivity activity) async {
    if (activity.type == ActivityType.update) return;

    if (activity.type == ActivityType.milestone) {
      final index = _milestones.indexWhere((item) => item.id == activity.id);
      if (index == -1) return;
      final previous = _milestones;
      final item = previous[index];
      final next = [...previous];
      next[index] = Milestone(
        id: item.id,
        planId: item.planId,
        title: item.title,
        description: item.description,
        date: item.date,
        isCompleted: !item.isCompleted,
        createdAt: item.createdAt,
        updatedAt: DateTime.now(),
      );
      _milestones = next;
      notifyListeners();
      try {
        await _repository.saveMilestones(next);
      } catch (_) {
        _milestones = previous;
        notifyListeners();
        rethrow;
      }
    } else {
      final index = _datedActivities.indexWhere(
        (item) => item.id == activity.id,
      );
      if (index == -1) return;
      final previous = _datedActivities;
      final item = previous[index];
      final next = [...previous];
      next[index] = DatedActivity(
        id: item.id,
        planId: item.planId,
        title: item.title,
        description: item.description,
        date: item.date,
        type: item.type,
        isCompleted: !(item.isCompleted ?? false),
        createdAt: item.createdAt,
        updatedAt: DateTime.now(),
      );
      _datedActivities = next;
      notifyListeners();
      try {
        await _repository.saveActivities(next);
      } catch (_) {
        _datedActivities = previous;
        notifyListeners();
        rethrow;
      }
    }
  }

  String _newId(String prefix) {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = _random.nextInt(1 << 32).toRadixString(36);
    return '$prefix-$stamp-$salt';
  }

  static List<CommunityActivity> _makeSampleActivities() {
    if (!kDebugMode) return [];
    final today = DateTime.now();
    DateTime day(int offset) =>
        DateTime(today.year, today.month, today.day + offset);
    return [
      CommunityActivity(
        id: 'sample-task-neighborhood-cleanup',
        title: 'Gather cleanup supplies',
        description:
            'Meet at the community garden and prepare gloves and bags.',
        date: day(1),
        type: ActivityType.task,
        isSample: true,
      ),
      CommunityActivity(
        id: 'sample-milestone-garden-launch',
        title: 'Community garden opens',
        description: 'Celebrate the first planting day with neighbors.',
        date: day(4),
        type: ActivityType.milestone,
        isSample: true,
      ),
      CommunityActivity(
        id: 'sample-update-volunteer-note',
        title: 'Volunteer update',
        description: 'Six neighbors have signed up for the weekend activity.',
        date: day(2),
        type: ActivityType.update,
        isSample: true,
      ),
    ];
  }
}
