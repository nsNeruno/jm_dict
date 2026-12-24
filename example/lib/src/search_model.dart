import 'package:flutter/foundation.dart';
import 'package:jm_dict/jm_dict.dart';

/// The state of the search page: the query, and the entries found so far.
///
/// Demonstrates paging with the `limit` and `offset` of [JMDict.search] and
/// [JMDict.count].
class SearchModel extends ChangeNotifier {
  /// The number of entries loaded at a time.
  static const int pageSize = 30;

  final JMDict _dictionary = JMDict();

  String keyword = '';
  JMDictMatchMode matchMode = JMDictMatchMode.contains;
  JMDictSort sort = JMDictSort.relevance;
  JMDictFilter filter = JMDictFilter.none;

  /// The entries loaded so far.
  List<JMDictEntry> entries = const [];

  /// The number of entries the query matches, once known.
  int? total;

  /// Whether the first page of a new query is being loaded.
  bool isSearching = false;

  /// Whether a further page is being loaded.
  bool isLoadingMore = false;

  /// The error of the last query, if it failed.
  Object? error;

  /// Counts the queries, so that the answer to an outdated one is dropped.
  int _generation = 0;

  /// Whether there is anything to search for.
  bool get hasQuery => keyword.trim().isNotEmpty || filter.isNotEmpty;

  /// Whether the query matches more entries than are loaded.
  bool get hasMore => (total ?? 0) > entries.length;

  /// Changes the given parts of the query and searches again.
  void setQuery({
    String? keyword,
    JMDictMatchMode? matchMode,
    JMDictSort? sort,
    JMDictFilter? filter,
  }) {
    this.keyword = keyword ?? this.keyword;
    this.matchMode = matchMode ?? this.matchMode;
    this.sort = sort ?? this.sort;
    this.filter = filter ?? this.filter;
    _search();
  }

  Future<List<JMDictEntry>> _page(int offset) => _dictionary.search(
    keyword: keyword,
    matchMode: matchMode,
    filter: filter,
    sort: sort,
    limit: pageSize,
    offset: offset,
  );

  Future<void> _search() async {
    final generation = ++_generation;
    isLoadingMore = false;
    error = null;
    if (!hasQuery) {
      entries = const [];
      total = null;
      isSearching = false;
      notifyListeners();
      return;
    }
    isSearching = true;
    notifyListeners();
    try {
      final (page, count) = await (
        _page(0),
        _dictionary.count(
          keyword: keyword,
          matchMode: matchMode,
          filter: filter,
        ),
      ).wait;
      if (generation != _generation) return;
      entries = page;
      total = count;
    } on Object catch (failure) {
      if (generation != _generation) return;
      error = failure;
      entries = const [];
      total = null;
    }
    isSearching = false;
    notifyListeners();
  }

  /// Loads the next page, if there is one and none is being loaded.
  Future<void> loadMore() async {
    if (isSearching || isLoadingMore || !hasMore) return;
    final generation = _generation;
    isLoadingMore = true;
    notifyListeners();
    try {
      final page = await _page(entries.length);
      if (generation != _generation) return;
      entries = [...entries, ...page];
      // The dictionary changed in the meantime if a page comes back empty.
      if (page.isEmpty) total = entries.length;
    } on Object catch (failure) {
      if (generation != _generation) return;
      error = failure;
    }
    isLoadingMore = false;
    notifyListeners();
  }
}
