import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

import 'format.dart';
import 'import_panel.dart';

/// Shows what is in the local database and lets the user replace or delete
/// it.
///
/// Demonstrates [JMDict.info] and [JMDict.clear].
class DictionaryPage extends StatefulWidget {
  const DictionaryPage({super.key});

  @override
  State<DictionaryPage> createState() => _DictionaryPageState();
}

class _DictionaryPageState extends State<DictionaryPage> {
  final JMDict _dictionary = JMDict();
  bool _deleting = false;

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete the dictionary?'),
        content: const Text(
          'The local database is emptied. You can import the dictionary '
          'again at any time.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    await _dictionary.clear();
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = _dictionary.info;
    return Scaffold(
      appBar: AppBar(title: const Text('Dictionary')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (info != null)
            Card.outlined(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  children: [
                    _Fact('Entries', formatCount(info.entryCount)),
                    _Fact(
                      'File created',
                      info.dictionaryDate == null
                          ? 'Unknown'
                          : formatDate(info.dictionaryDate!),
                    ),
                    _Fact('Imported', formatDate(info.importedAt.toLocal())),
                    _Fact(
                      'Glossary languages',
                      info.languages == null
                          ? 'All'
                          : info.languages!
                                .map((language) => language.description)
                                .join(', '),
                    ),
                    _Fact(
                      'Content',
                      info.commonOnly ? 'Common words only' : 'All words',
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 24),
          Text('Replace the dictionary', style: theme.textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(
            'The current dictionary stays searchable until the new one is '
            'complete.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          ImportPanel(
            replace: true,
            onImported: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('The dictionary was replaced.')),
              );
              setState(() {});
            },
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: _deleting ? null : _delete,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete the dictionary'),
            style: TextButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
          ),
          const Divider(height: 48),
          Text(
            'This app uses the JMdict/EDICT dictionary file. This file is the '
            'property of the Electronic Dictionary Research and Development '
            "Group, and is used in conformance with the Group's licence "
            '(Creative Commons Attribution-ShareAlike).\n'
            'https://www.edrdg.org/edrdg/licence.html',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 148,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(child: Text(value, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
