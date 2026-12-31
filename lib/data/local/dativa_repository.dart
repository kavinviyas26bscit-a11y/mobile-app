import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/calendar_plan.dart';
import '../../domain/models/dated_activity.dart';
import '../../domain/models/milestone.dart';

class DativaRepository {
  const DativaRepository();

  static const _plansKey = 'dativa.plans.v1';
  static const _activitiesKey = 'dativa.activities.v1';
  static const _milestonesKey = 'dativa.milestones.v1';

  Future<List<CalendarPlan>> loadPlans() =>
      _loadList(_plansKey, CalendarPlan.fromJson);

  Future<List<DatedActivity>> loadActivities() =>
      _loadList(_activitiesKey, DatedActivity.fromJson);

  Future<List<Milestone>> loadMilestones() =>
      _loadList(_milestonesKey, Milestone.fromJson);

  Future<void> savePlans(List<CalendarPlan> plans) =>
      _saveList(_plansKey, plans.map((item) => item.toJson()));

  Future<void> saveActivities(List<DatedActivity> activities) =>
      _saveList(_activitiesKey, activities.map((item) => item.toJson()));

  Future<void> saveMilestones(List<Milestone> milestones) =>
      _saveList(_milestonesKey, milestones.map((item) => item.toJson()));

  Future<List<T>> _loadList<T>(
    String key,
    T Function(Map<String, Object?>) decode,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final stored = preferences.getString(key);
    if (stored == null) return [];

    final values = jsonDecode(stored) as List<Object?>;
    return values
        .map((value) => decode(Map<String, Object?>.from(value! as Map)))
        .toList(growable: false);
  }

  Future<void> _saveList(
    String key,
    Iterable<Map<String, Object?>> values,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      key,
      jsonEncode(values.toList(growable: false)),
    );
    if (!saved) throw StateError('Could not write $key to local storage.');
  }
}
