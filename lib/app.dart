import 'package:flutter/material.dart';

import 'core/widgets/dativa_bottom_navigation.dart';
import 'domain/models/community_activity.dart';
import 'features/activities/presentation/activities_screen.dart';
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
  int _selectedIndex = 0;

  static const _activities = <CommunityActivity>[];

  static const _screens = <Widget>[
    DashboardScreen(activities: _activities),
    CalendarScreen(activities: _activities),
    ActivitiesScreen(activities: _activities),
    UpdatesScreen(),
    MilestonesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dativa',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _screens),
        bottomNavigationBar: DativaBottomNavigation(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }
}
