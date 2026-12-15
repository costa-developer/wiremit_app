import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import '../../domain/repositories.dart';
import '../dashboard/dashboard_providers.dart';
import '../dashboard/dashboard_widgets.dart';

/// All activity. The list is built lazily, so 1,000 items scroll smoothly.
class ActivityScreen extends ConsumerWidget {
  const ActivityScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(activityProvider);
    try {
      await ref.read(activityProvider.future);
    } on Object {
      // The error state is shown by the list itself.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.wm;
    final activity = ref.watch(activityProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: SafeArea(
        child: activity.when(
          loading: () => const SingleChildScrollView(
            physics: NeverScrollableScrollPhysics(),
            padding: EdgeInsets.all(WmSpacing.screen),
            child: ActivitySkeleton(),
          ),
          error: (error, _) => ErrorView(
            message: error is RepositoryException
                ? error.message
                : 'We could not load your activity. Please try again.',
            onRetry: () => ref.invalidate(activityProvider),
          ),
          data: (items) {
            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(WmSpacing.screen),
                  child: Text(
                    'No activity yet. Your payments will show up here.',
                    textAlign: TextAlign.center,
                    style: WmTypography.body.copyWith(color: c.textSecondary),
                  ),
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: () => _refresh(ref),
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: WmSpacing.screen,
                  vertical: WmSpacing.sm,
                ),
                itemCount: items.length,
                separatorBuilder: (_, _) => Divider(height: 1, color: c.border),
                itemBuilder: (context, index) =>
                    ActivityRow(key: ValueKey(items[index].id), item: items[index]),
              ),
            );
          },
        ),
      ),
    );
  }
}
