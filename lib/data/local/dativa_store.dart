import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../domain/models/calendar_plan.dart';
import '../../domain/models/community_activity.dart';
import '../../domain/models/dated_activity.dart';
import '../../domain/models/milestone.dart';
import 'dativa_repository.dart';

class DativaStore extends ChangeNotifier {
  DativaStore({DativaRepository repository = const DativaRepository()}) : _repository = repository;

  final DativaRepository _repository;
  final Random _random = Random();
  List<CalendarPlan> _plans = [];
  List<DatedActivity> _datedActivities = [];
  List<Milestone> _milestones = [];
  bool _isLoaded = false;
  String? _loadError;

  List<CalendarPlan> get plans => List.unmodifiable(_plans);
  bool get isLoaded => _isLoaded;
  String? get loadError => _loadError;

  List<CommunityActivity> get activities => [
        ..._datedActivities.map(CommunityActivity.fromDatedActivity),
        ..._milestones.map(CommunityActivity.fromMilestone),
      ]..sort((first, second) => first.date.compareTo(second.date));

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

  Future<void> toggleCompletion(CommunityActivity activity) async {
    if (activity.type == ActivityType.update) return;

    if (activity.type == ActivityType.milestone) {
      final index = _milestones.indexWhere((item) => item.id == activity.id);
      if (index == -1) return;
      final item = _milestones[index];
      final next = [..._milestones];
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
      await _repository.saveMilestones(next);
      _milestones = next;
    } else {
      final index = _datedActivities.indexWhere((item) => item.id == activity.id);
      if (index == -1) return;
      final item = _datedActivities[index];
      final next = [..._datedActivities];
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
      await _repository.saveActivities(next);
      _datedActivities = next;
    }

    notifyListeners();
  }

  String _newId(String prefix) {
    final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final salt = _random.nextInt(1 << 32).toRadixString(36);
    return '$prefix-$stamp-$salt';
  }
}
