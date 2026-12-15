@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wm_ui/wm_ui.dart';

Widget _chips(ThemeData theme) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: theme,
    home: Scaffold(
      body: Center(
        child: RepaintBoundary(
          key: const Key('golden'),
          child: const Padding(
            padding: EdgeInsets.all(WmSpacing.lg),
            child: Wrap(
              spacing: WmSpacing.sm,
              runSpacing: WmSpacing.sm,
              children: [
                WmStatusChip(status: WmStatus.pending),
                WmStatusChip(status: WmStatus.paid),
                WmStatusChip(status: WmStatus.active),
                WmStatusChip(status: WmStatus.failed),
                WmStatusChip(status: WmStatus.cancelled),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('status chips, light theme', (tester) async {
    await tester.pumpWidget(_chips(WmTheme.light));
    await expectLater(
      find.byKey(const Key('golden')),
      matchesGoldenFile('goldens/status_chips_light.png'),
    );
  });

  testWidgets('status chips, dark theme', (tester) async {
    await tester.pumpWidget(_chips(WmTheme.dark));
    await expectLater(
      find.byKey(const Key('golden')),
      matchesGoldenFile('goldens/status_chips_dark.png'),
    );
  });
}
