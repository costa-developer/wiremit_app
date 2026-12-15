import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wm_ui/wm_ui.dart';

import 'core/settings/settings_providers.dart';
import 'features/gallery/component_gallery_screen.dart';
import 'features/shell/main_shell.dart';

class WiremitApp extends ConsumerWidget {
  const WiremitApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp(
      title: 'Wiremit',
      debugShowCheckedModeBanner: false,
      theme: WmTheme.light,
      darkTheme: WmTheme.dark,
      themeMode: themeMode,
      // Builder gives us a context that sits below the Navigator.
      home: Builder(
        builder: (context) => MainShell(
          onOpenGallery: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ComponentGalleryScreen(),
            ),
          ),
        ),
      ),
    );
  }
}
