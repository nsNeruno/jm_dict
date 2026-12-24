import 'dart:async';

import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

import 'dictionary_page.dart';
import 'entry_page.dart';
import 'entry_tile.dart';
import 'filter_page.dart';
import 'format.dart';
import 'search_model.dart';

/// Searches the dictionary as the user types.
///
/// Demonstrates [JMDict.search] with a match mode, a filter, a sort order and
/// paging.
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, required this.onDictionaryChanged});

  /// Called after the dictionary was replaced or deleted.
  final VoidCallback onDictionaryChanged;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  /// Keywords that show what the search understands.
  static const List<(String, String)> _suggestions = [
    ('kensaku', 'romaji'),
    ('けんさく', 'kana'),
    ('検索', 'kanji'),
    ('tabe物', 'mixed'),
    ('dog', 'meaning'),
  ];

  final SearchModel _model = SearchModel();
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final position = _scrollController.position;
      if (position.pixels > position.maxScrollExtent - 600) _model.loadMore();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _scrollController.dispose();
    _model.dispose();
    super.dispose();
  }

  /// Searches a moment after the user stopped typing.
  void _onChanged(String text) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 250),
      () => _model.setQuery(keyword: text),
    );
  }

  /// Searches for [keyword] right away.
  void _lookUp(String keyword) {
    _debounce?.cancel();
    _controller.text = keyword;
    _model.setQuery(keyword: keyword);
    if (_scrollController.hasClients) _scrollController.jumpTo(0);
  }

  Future<void> _openEntry(JMDictEntry entry) async {
    _focusNode.unfocus();
    final reference = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => EntryPage(entry: entry)),
    );
    // The entry page pops with a cross-reference the user tapped. The entry
    // it refers to is the best match for it.
    if (reference != null) _lookUp(reference);
  }

  Future<void> _editFilter() async {
    _focusNode.unfocus();
    final filter = await Navigator.push<JMDictFilter>(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => FilterPage(filter: _model.filter),
      ),
    );
    if (filter != null) _model.setQuery(filter: filter);
  }

  Future<void> _openDictionary() async {
    _focusNode.unfocus();
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (context) => const DictionaryPage()),
    );
    if (!mounted) return;
    // The dictionary may have been replaced or deleted.
    widget.onDictionaryChanged();
    _model.setQuery();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('JMdict'),
      actions: [
        IconButton(
          tooltip: 'Dictionary',
          onPressed: _openDictionary,
          icon: const Icon(Icons.menu_book_outlined),
        ),
      ],
    ),
    body: ListenableBuilder(
      listenable: _model,
      builder: (context, _) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: SearchBar(
              controller: _controller,
              focusNode: _focusNode,
              hintText: 'Kana, romaji, kanji or meaning',
              elevation: const WidgetStatePropertyAll(0),
              leading: const Icon(Icons.search),
              trailing: [
                if (_controller.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear',
                    onPressed: () => _lookUp(''),
                    icon: const Icon(Icons.close),
                  ),
              ],
              onChanged: _onChanged,
              onSubmitted: _lookUp,
            ),
          ),
          _QueryOptions(model: _model, onEditFilter: _editFilter),
          const Divider(height: 1),
          Expanded(child: _buildResults(context)),
        ],
      ),
    ),
  );

  Widget _buildResults(BuildContext context) {
    final theme = Theme.of(context);
    if (!_model.hasQuery) {
      return _Hint(
        suggestions: _suggestions,
        onSuggestion: _lookUp,
        entryCount: JMDict().entryCount,
      );
    }
    if (_model.error case final error?) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('$error', textAlign: TextAlign.center),
        ),
      );
    }
    final total = _model.total;
    if (total == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (total == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No entry matches.\n'
            'Try another match mode or fewer filters.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      );
    }
    final entries = _model.entries;
    return Column(
      children: [
        // Shown while a new query replaces the current result.
        SizedBox(
          height: 2,
          child: _model.isSearching ? const LinearProgressIndicator() : null,
        ),
        Expanded(
          child: ListView.separated(
            controller: _scrollController,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            // One row for the count, one for the "loading more" indicator.
            itemCount: entries.length + 2,
            separatorBuilder: (context, index) =>
                index == 0 ? const SizedBox.shrink() : const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    total == 1 ? '1 entry' : '${formatCount(total)} entries',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                );
              }
              if (index > entries.length) {
                return _model.hasMore
                    ? const Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : const SizedBox(height: 24);
              }
              final entry = entries[index - 1];
              return EntryTile(entry: entry, onTap: () => _openEntry(entry));
            },
          ),
        ),
      ],
    );
  }
}

/// The match mode, the sort order and the filter of the query.
class _QueryOptions extends StatelessWidget {
  const _QueryOptions({required this.model, required this.onEditFilter});

  final SearchModel model;
  final VoidCallback onEditFilter;

  /// The number of criteria the filter sets besides "common only", which has
  /// a chip of its own.
  int get _criteria {
    final filter = model.filter;
    return [
      filter.partOfSpeeches,
      filter.fields,
      filter.miscellaneous,
      filter.dialects,
      filter.languages,
    ].where((criterion) => criterion.isNotEmpty).length;
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Row(
      spacing: 8,
      children: [
        ActionChip(
          avatar: const Icon(Icons.tune, size: 18),
          label: Text(_criteria == 0 ? 'Filters' : 'Filters · $_criteria'),
          onPressed: onEditFilter,
        ),
        FilterChip(
          label: const Text('Common'),
          selected: model.filter.commonOnly,
          onSelected: (selected) => model.setQuery(
            filter: model.filter.copyWith(commonOnly: selected),
          ),
        ),
        _MenuChip<JMDictMatchMode>(
          icon: Icons.text_fields,
          value: model.matchMode,
          values: JMDictMatchMode.values,
          label: matchModeLabel,
          onSelected: (mode) => model.setQuery(matchMode: mode),
        ),
        _MenuChip<JMDictSort>(
          icon: Icons.sort,
          value: model.sort,
          values: JMDictSort.values,
          label: sortLabel,
          onSelected: (sort) => model.setQuery(sort: sort),
        ),
      ],
    ),
  );
}

/// A chip that opens a menu to choose one of [values].
class _MenuChip<T> extends StatelessWidget {
  const _MenuChip({
    required this.icon,
    required this.value,
    required this.values,
    required this.label,
    required this.onSelected,
  });

  final IconData icon;
  final T value;
  final List<T> values;
  final String Function(T value) label;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) => MenuAnchor(
    menuChildren: [
      for (final option in values)
        MenuItemButton(
          leadingIcon: Icon(
            Icons.check,
            color: option == value ? null : Colors.transparent,
          ),
          onPressed: () => onSelected(option),
          child: Text(label(option)),
        ),
    ],
    builder: (context, controller, child) => ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label(value)),
      onPressed: () =>
          controller.isOpen ? controller.close() : controller.open(),
    ),
  );
}

/// Shown while there is no query: what can be typed, with examples.
class _Hint extends StatelessWidget {
  const _Hint({
    required this.suggestions,
    required this.onSuggestion,
    required this.entryCount,
  });

  final List<(String, String)> suggestions;
  final ValueChanged<String> onSuggestion;
  final int entryCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          'Search ${formatCount(entryCount)} entries',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        Text(
          'Type a word the way you know it. Scripts can be mixed: the part '
          'you know in kanji, the rest in kana or romaji.',
          style: theme.textTheme.bodyMedium?.copyWith(color: muted),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (keyword, kind) in suggestions)
              ActionChip(
                label: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: keyword),
                      TextSpan(
                        text: '  $kind',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: muted,
                        ),
                      ),
                    ],
                  ),
                  locale: japanese,
                ),
                onPressed: () => onSuggestion(keyword),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Without a keyword, the filters list every entry they match, for '
          'example all words of a dialect.',
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ],
    );
  }
}
