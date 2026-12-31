import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../theme/app_tokens.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeader(
            title: 'Calendar',
            subtitle: 'Plan what is happening in your community.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
              children: const [
                AppSurfaceCard(
                  child: AppEmptyState(
                    icon: Icons.calendar_month_outlined,
                    title: 'Your calendar starts here',
                    message: 'Dated tasks, milestones, and community updates will appear here.',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
