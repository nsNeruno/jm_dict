import 'package:flutter/material.dart';

import 'import_panel.dart';

/// Shown on the first run, while there is no dictionary to search yet.
class SetupPage extends StatelessWidget {
  const SetupPage({super.key, required this.onImported});

  /// Called once a dictionary has been imported.
  final VoidCallback onImported;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const SizedBox(height: 24),
                Text(
                  '辞書',
                  locale: const Locale('ja'),
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Set up the dictionary',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'JMdict has to be imported into a local database once '
                  'before it can be searched. Choose what to keep and where '
                  'to take the file from.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                ImportPanel(onImported: onImported),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
