import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

import 'format.dart';

/// The dictionary file shipped with the example, declared in `pubspec.yaml`.
const String bundledDictionary = 'assets/raw/JMdict.gz';

/// Lets the user choose what to import and where from, and shows the progress
/// of the import.
///
/// Demonstrates [JMDict.initFromAsset], [JMDict.initFromNetwork],
/// [JMDict.update], [JMDictImportOptions] and [JMDictProgress].
class ImportPanel extends StatefulWidget {
  const ImportPanel({
    super.key,
    required this.onImported,
    this.replace = false,
  });

  /// Called after an import completed.
  final VoidCallback onImported;

  /// Whether a dictionary is already there and gets replaced.
  final bool replace;

  @override
  State<ImportPanel> createState() => _ImportPanelState();
}

class _ImportPanelState extends State<ImportPanel> {
  final JMDict _dictionary = JMDict();

  // Start from what the current dictionary holds. A dictionary without a
  // language restriction holds all of them.
  late final Set<SenseLanguage> _languages = {
    ...(_dictionary.info?.languages ??
        (widget.replace ? glossaryLanguages : const [SenseLanguage.eng])),
  };
  late bool _commonOnly = _dictionary.info?.commonOnly ?? false;

  JMDictProgress? _progress;
  String? _error;

  bool get _busy => _progress != null;

  JMDictImportOptions get _options => JMDictImportOptions(
    // null keeps every language of the file.
    languages: _languages.length == glossaryLanguages.length
        ? null
        : _languages,
    commonOnly: _commonOnly,
  );

  Future<void> _import(
    Future<void> Function(JMDictProgressCallback onProgress) start,
  ) async {
    setState(() {
      _error = null;
      _progress = const JMDictProgress(stage: JMDictImportStage.preparing);
    });
    try {
      await start((progress) {
        if (mounted) setState(() => _progress = progress);
      });
      if (mounted) widget.onImported();
    } on JMDictException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.cause == null
              ? error.message
              : '${error.message}\n${error.cause}';
        });
      }
    } finally {
      if (mounted) setState(() => _progress = null);
    }
  }

  void _importBundled() => _import(
    (onProgress) => _dictionary.initFromAsset(
      assetPath: bundledDictionary,
      forceUpdate: widget.replace,
      options: _options,
      onProgress: onProgress,
    ),
  );

  void _download() => _import(
    (onProgress) => widget.replace
        // update() always downloads. Searches keep using the current
        // dictionary until the new one is complete.
        ? _dictionary.update(
            timeout: const Duration(seconds: 30),
            options: _options,
            onProgress: onProgress,
          )
        : _dictionary.initFromNetwork(
            timeout: const Duration(seconds: 30),
            options: _options,
            onProgress: onProgress,
          ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Glossary languages', style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final language in glossaryLanguages)
              FilterChip(
                label: Text(language.description),
                selected: _languages.contains(language),
                onSelected: _busy
                    ? null
                    : (selected) => setState(() {
                        if (selected) {
                          _languages.add(language);
                        } else if (_languages.length > 1) {
                          _languages.remove(language);
                        }
                      }),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Fewer languages make a smaller database and faster searches. '
          'English alone needs about 48 MB, all nine about 96 MB.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Common words only'),
          subtitle: const Text('About 22,000 of the 190,000 entries'),
          value: _commonOnly,
          onChanged: _busy
              ? null
              : (value) => setState(() => _commonOnly = value),
        ),
        const SizedBox(height: 16),
        if (_progress case final progress?)
          _ProgressCard(progress: progress)
        else ...[
          FilledButton.icon(
            onPressed: _importBundled,
            icon: const Icon(Icons.inventory_2_outlined),
            label: const Text('Import the bundled file'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _download,
            icon: const Icon(Icons.cloud_download_outlined),
            label: const Text('Download the latest file (22 MB)'),
          ),
        ],
        if (_error case final error?) ...[
          const SizedBox(height: 16),
          Card(
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.onErrorContainer),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});

  final JMDictProgress progress;

  String get _status => switch (progress.stage) {
    JMDictImportStage.preparing => 'Opening the dictionary file…',
    JMDictImportStage.importing =>
      '${formatCount(progress.entriesProcessed)} entries imported',
    JMDictImportStage.finalizing => 'Finishing…',
    JMDictImportStage.done => 'Done',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fraction = progress.fraction;
    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(_status, style: theme.textTheme.titleSmall),
                ),
                if (fraction != null)
                  Text(
                    '${(fraction * 100).round()} %',
                    style: theme.textTheme.titleSmall,
                  ),
              ],
            ),
            // A download that does not announce its size has no fraction.
            LinearProgressIndicator(
              value: fraction,
              borderRadius: BorderRadius.circular(4),
            ),
            Text(
              'The dictionary is imported on a background isolate. '
              'This takes from a few seconds to a few minutes.',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
