import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

import 'format.dart';

/// Edits a [JMDictFilter] and pops with the result.
class FilterPage extends StatefulWidget {
  const FilterPage({super.key, required this.filter});

  /// The filter to start from.
  final JMDictFilter filter;

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  late JMDictFilter _filter = widget.filter;

  /// The glossary languages that were imported.
  final List<SenseLanguage> _languages = [
    ...JMDict().info?.languages ?? glossaryLanguages,
  ];

  /// Lets the user tick values of one kind of tag.
  ///
  /// The picker is the same for every kind, because all tag enums implement
  /// [JMDictTag].
  Future<Set<T>?> _pick<T extends JMDictTag>(
    String title,
    List<T> values,
    Set<T> selected,
  ) => Navigator.push<Set<T>>(
    context,
    MaterialPageRoute(
      builder: (context) =>
          TagPickerPage<T>(title: title, values: values, selected: selected),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Filters'),
        actions: [
          TextButton(
            onPressed: _filter.isEmpty
                ? null
                : () => setState(() => _filter = JMDictFilter.none),
            child: const Text('Reset'),
          ),
        ],
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Common words only'),
            value: _filter.commonOnly,
            onChanged: (value) =>
                setState(() => _filter = _filter.copyWith(commonOnly: value)),
          ),
          _TagTile<PartOfSpeech>(
            title: 'Part of speech',
            selected: _filter.partOfSpeeches,
            onTap: () async {
              final picked = await _pick(
                'Part of speech',
                PartOfSpeech.values,
                _filter.partOfSpeeches,
              );
              if (picked != null) {
                setState(
                  () => _filter = _filter.copyWith(partOfSpeeches: picked),
                );
              }
            },
          ),
          _TagTile<SenseField>(
            title: 'Field',
            selected: _filter.fields,
            onTap: () async {
              final picked = await _pick(
                'Field',
                SenseField.values,
                _filter.fields,
              );
              if (picked != null) {
                setState(() => _filter = _filter.copyWith(fields: picked));
              }
            },
          ),
          _TagTile<SenseMiscellaneous>(
            title: 'Usage',
            selected: _filter.miscellaneous,
            onTap: () async {
              final picked = await _pick(
                'Usage',
                SenseMiscellaneous.values,
                _filter.miscellaneous,
              );
              if (picked != null) {
                setState(
                  () => _filter = _filter.copyWith(miscellaneous: picked),
                );
              }
            },
          ),
          _TagTile<Dialect>(
            title: 'Dialect',
            selected: _filter.dialects,
            onTap: () async {
              final picked = await _pick(
                'Dialect',
                Dialect.values,
                _filter.dialects,
              );
              if (picked != null) {
                setState(() => _filter = _filter.copyWith(dialects: picked));
              }
            },
          ),
          // Choosing a language only makes sense when several were imported.
          if (_languages.length > 1) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Glossary languages',
                style: theme.textTheme.titleSmall,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  for (final language in _languages)
                    FilterChip(
                      label: Text(language.description),
                      selected: _filter.languages.contains(language),
                      onSelected: (selected) => setState(() {
                        _filter = _filter.copyWith(
                          languages: selected
                              ? {..._filter.languages, language}
                              : _filter.languages.difference({language}),
                        );
                      }),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'With no language selected, meanings are searched and shown in '
                'every imported language.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: () => Navigator.pop(context, _filter),
            child: const Text('Apply'),
          ),
        ),
      ),
    );
  }
}

class _TagTile<T extends JMDictTag> extends StatelessWidget {
  const _TagTile({
    required this.title,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final Set<T> selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(title),
    subtitle: Text(
      selected.isEmpty
          ? 'Any'
          : selected.map((tag) => capitalize(tag.description)).join(', '),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    ),
    trailing: const Icon(Icons.chevron_right),
    onTap: onTap,
  );
}

/// A searchable checklist of the values of one tag enum.
class TagPickerPage<T extends JMDictTag> extends StatefulWidget {
  const TagPickerPage({
    super.key,
    required this.title,
    required this.values,
    required this.selected,
  });

  final String title;
  final List<T> values;
  final Set<T> selected;

  @override
  State<TagPickerPage<T>> createState() => _TagPickerPageState<T>();
}

class _TagPickerPageState<T extends JMDictTag> extends State<TagPickerPage<T>> {
  late final Set<T> _selected = {...widget.selected};
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final query = _query.toLowerCase();
    final visible = [
      for (final value in widget.values)
        if (value.description.toLowerCase().contains(query) ||
            value.code.toLowerCase().contains(query))
          value,
    ];
    return PopScope<Set<T>>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        // Leaving the page in any way applies the selection.
        if (!didPop) Navigator.pop(context, _selected);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          actions: [
            TextButton(
              onPressed: _selected.isEmpty
                  ? null
                  : () => setState(_selected.clear),
              child: const Text('Clear'),
            ),
          ],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Find a value',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final value = visible[index];
                  return CheckboxListTile(
                    dense: true,
                    title: Text(capitalize(value.description)),
                    subtitle: Text(value.code),
                    value: _selected.contains(value),
                    onChanged: (checked) => setState(() {
                      if (checked ?? false) {
                        _selected.add(value);
                      } else {
                        _selected.remove(value);
                      }
                    }),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
