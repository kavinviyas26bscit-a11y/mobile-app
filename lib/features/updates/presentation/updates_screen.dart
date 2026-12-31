import 'package:flutter/material.dart';

import '../../../core/widgets/app_empty_state.dart';
import '../../../core/widgets/app_page_header.dart';
import '../../../core/widgets/app_surface_card.dart';
import '../../../theme/app_tokens.dart';

class UpdatesScreen extends StatelessWidget {
  const UpdatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeader(
            title: 'Updates',
            subtitle: 'News and notes from your community.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
              children: const [
                AppSurfaceCard(
                  child: AppEmptyState(
                    icon: Icons.dynamic_feed_outlined,
                    title: 'No updates yet',
                    message: 'Community updates will show up here when they are added.',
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
