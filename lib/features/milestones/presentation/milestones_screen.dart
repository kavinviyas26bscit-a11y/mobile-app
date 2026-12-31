import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../theme/app_tokens.dart';

class MilestonesScreen extends StatelessWidget {
  const MilestonesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeader(
            title: 'Milestones',
            subtitle: 'Celebrate progress together.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
              children: const [
                AppSurfaceCard(
                  child: AppEmptyState(
                    icon: Icons.flag_outlined,
                    title: 'No milestones yet',
                    message: 'Community goals and achievements will appear here.',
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
