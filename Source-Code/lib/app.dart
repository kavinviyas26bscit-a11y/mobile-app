import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/widgets/app_loading_state.dart';
import 'core/widgets/dativa_bottom_navigation.dart';
import 'data/local/dativa_store.dart';
import 'domain/models/community_activity.dart';
import 'domain/models/dated_activity.dart';
import 'features/activities/presentation/activities_screen.dart';
import 'features/activities/presentation/activity_editor_dialog.dart';
import 'features/calendar/presentation/calendar_screen.dart';
import 'features/calendar/presentation/dashboard_screen.dart';
import 'features/milestones/presentation/milestones_screen.dart';
import 'features/updates/presentation/updates_screen.dart';
import 'theme/app_theme.dart';

class DativaApp extends StatefulWidget {
  const DativaApp({super.key});

  @override
  State<DativaApp> createState() => _DativaAppState();
}

class _DativaAppState extends State<DativaApp> {
  static const _wideLayoutBreakpoint = 840.0;

  late final DativaStore _store;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _store = DativaStore();
    unawaited(_store.load());
  }

  @override
  void dispose() {
    _store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _store,
      builder: (context, _) {
        final activities = _store.activities;
        final screens = <Widget>[
          DashboardScreen(
            activities: activities,
            onToggleCompletion: _store.toggleCompletion,
            onOpenActivities: () => setState(() => _selectedIndex = 2),
          ),
          CalendarScreen(
            activities: activities,
            onToggleCompletion: _store.toggleCompletion,
            onOpenActivities: () => setState(() => _selectedIndex = 2),
          ),
          ActivitiesScreen(
            activities: activities,
            plans: _store.plans,
            hasSampleContent: _store.hasSampleActivities,
            onClearSampleContent: _store.clearSampleActivities,
            onSaveActivity: _saveActivity,
            onSavePlan: _savePlan,
            onDeleteActivity: _store.deleteActivity,
            onDeletePlan: _store.deletePlan,
            onToggleCompletion: _store.toggleCompletion,
          ),
          UpdatesScreen(
            activities: activities,
            onOpenActivities: () => setState(() => _selectedIndex = 2),
          ),
          MilestonesScreen(
            activities: activities,
            onOpenActivities: () => setState(() => _selectedIndex = 2),
            onToggleCompletion: _store.toggleCompletion,
          ),
        ];

        return MaterialApp(
          title: 'Dativa',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: Scaffold(
            body: !_store.isLoaded
                ? const AppLoadingState(
                    title: 'Loading your community',
                    message: 'Getting your saved plans and activities ready.',
                  )
                : _store.loadError != null
                ? _loadErrorView()
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final useNavigationRail =
                          constraints.maxWidth >= _wideLayoutBreakpoint;
                      return Row(
                        children: [
                          if (useNavigationRail)
                            SafeArea(
                              child: NavigationRail(
                                labelType: NavigationRailLabelType.all,
                                selectedIndex: _selectedIndex,
                                onDestinationSelected: (index) =>
                                    setState(() => _selectedIndex = index),
                                destinations: const [
                                  NavigationRailDestination(
                                    icon: Icon(Icons.home_outlined),
                                    selectedIcon: Icon(Icons.home),
                                    label: Text('Home'),
                                  ),
                                  NavigationRailDestination(
                                    icon: Icon(Icons.calendar_month_outlined),
                                    selectedIcon: Icon(Icons.calendar_month),
                                    label: Text('Calendar'),
                                  ),
                                  NavigationRailDestination(
                                    icon: Icon(Icons.view_list_outlined),
                                    selectedIcon: Icon(Icons.view_list),
                                    label: Text('Activities'),
                                  ),
                                  NavigationRailDestination(
                                    icon: Icon(Icons.dynamic_feed_outlined),
                                    selectedIcon: Icon(Icons.dynamic_feed),
                                    label: Text('Updates'),
                                  ),
                                  NavigationRailDestination(
                                    icon: Icon(Icons.flag_outlined),
                                    selectedIcon: Icon(Icons.flag),
                                    label: Text('Milestones'),
                                  ),
                                ],
                              ),
                            ),
                          Expanded(
                            child: IndexedStack(
                              index: _selectedIndex,
                              children: screens,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
            bottomNavigationBar: _store.isLoaded && _store.loadError == null
                ? LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth >= _wideLayoutBreakpoint) {
                        return const SizedBox.shrink();
                      }
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: DativaBottomNavigation(
                            selectedIndex: _selectedIndex,
                            onDestinationSelected: (index) =>
                                setState(() => _selectedIndex = index),
                          ),
                        ),
                      );
                    },
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _loadErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storage_outlined, size: 40),
            const SizedBox(height: 16),
            Semantics(
              liveRegion: true,
              child: Text('We could not load your saved community data.'),
            ),
            const SizedBox(height: 8),
            Text(
              'Try again. If it still does not load, check your device storage settings.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _store.load,
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveActivity(ActivityDraft draft) async {
    switch (draft.type) {
      case ActivityType.task:
        if (draft.id == null) {
          await _store.addDatedActivity(
            title: draft.title,
            description: draft.description,
            date: draft.date,
            type: DatedActivityType.task,
            planId: draft.planId,
          );
        } else {
          await _store.updateDatedActivity(
            id: draft.id!,
            title: draft.title,
            description: draft.description,
            date: draft.date,
            planId: draft.planId,
          );
        }
        break;
      case ActivityType.update:
        if (draft.id == null) {
          await _store.addDatedActivity(
            title: draft.title,
            description: draft.description,
            date: draft.date,
            type: DatedActivityType.update,
            planId: draft.planId,
          );
        } else {
          await _store.updateDatedActivity(
            id: draft.id!,
            title: draft.title,
            description: draft.description,
            date: draft.date,
            planId: draft.planId,
          );
        }
        break;
      case ActivityType.milestone:
        if (draft.id == null) {
          await _store.addMilestone(
            title: draft.title,
            description: draft.description,
            date: draft.date,
            planId: draft.planId,
          );
        } else {
          await _store.updateMilestone(
            id: draft.id!,
            title: draft.title,
            description: draft.description,
            date: draft.date,
            planId: draft.planId,
          );
        }
        break;
    }
  }

  Future<void> _savePlan(PlanDraft draft) {
    if (draft.id == null) {
      return _store.addPlan(
        title: draft.title,
        description: draft.description,
        startDate: draft.startDate,
        endDate: draft.endDate,
      );
    }
    return _store.updatePlan(
      id: draft.id!,
      title: draft.title,
      description: draft.description,
      startDate: draft.startDate,
      endDate: draft.endDate,
    );
  }
}
