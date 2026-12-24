import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

import 'format.dart';

/// Everything the dictionary knows about one entry.
///
/// Pops with a keyword when the user taps a cross-reference or an antonym, so
/// that the search page can look it up.
class EntryPage extends StatelessWidget {
  const EntryPage({super.key, required this.entry});

  final JMDictEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final kanji = entry.kanjiElements?.toList() ?? const <KanjiElement>[];
    final readings = entry.readingElements.toList();
    final headword = kanji.isEmpty
        ? readings.first.element
        : kanji.first.element;

    // In the multilingual file every sense is written in one language.
    final sensesByLanguage = <SenseLanguage, List<SenseElement>>{};
    for (final sense in entry.senseElements) {
      final language = sense.glossaries.isEmpty
          ? SenseLanguage.eng
          : sense.glossaries.first.language;
      (sensesByLanguage[language] ??= []).add(sense);
    }

    return Scaffold(
      appBar: AppBar(title: Text(headword, locale: japanese)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(headword, locale: japanese, style: theme.textTheme.displaySmall),
          if (kanji.isNotEmpty)
            Text(
              readings.first.element,
              locale: japanese,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.primary,
              ),
            ),
          if (kanji.isNotEmpty) ...[
            const _SectionTitle('Written forms'),
            for (final element in kanji)
              _FormRow(
                text: element.element,
                tags: [
                  if (element.isCommon) 'common',
                  if (element.frequencyOfUseRanking case final ranking?)
                    'top ${formatCount(ranking * 500)}',
                  ...?element.information?.map((info) => info.description),
                ],
              ),
          ],
          const _SectionTitle('Readings'),
          for (final element in readings)
            _FormRow(
              text: element.element,
              detail: element.romaji,
              tags: [
                if (element.isCommon) 'common',
                if (element.frequencyOfUseRanking case final ranking?)
                  'top ${formatCount(ranking * 500)}',
                ...?element.information?.map((info) => info.description),
                if (element.noKanji) 'not a true reading of the kanji',
                if (element.readingRestrictions case final restrictions?)
                  'only for ${restrictions.join(', ')}',
              ],
            ),
          for (final MapEntry(key: language, value: senses)
              in sensesByLanguage.entries) ...[
            _SectionTitle(
              sensesByLanguage.length == 1
                  ? 'Meanings'
                  : 'Meanings · ${language.description}',
            ),
            for (final (index, sense) in senses.indexed)
              _SenseBlock(number: index + 1, sense: sense),
          ],
          const SizedBox(height: 24),
          Text(
            'JMdict entry ${entry.entrySequence}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

/// A written form or a reading with its tags.
class _FormRow extends StatelessWidget {
  const _FormRow({required this.text, required this.tags, this.detail});

  final String text;
  final String? detail;
  final List<String> tags;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(text, locale: japanese, style: theme.textTheme.titleMedium),
          if (detail != null)
            Text(
              detail!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          for (final tag in tags) TagLabel(tag, highlighted: tag == 'common'),
        ],
      ),
    );
  }
}

/// One meaning with its tags, remarks and references.
class _SenseBlock extends StatelessWidget {
  const _SenseBlock({required this.number, required this.sense});

  final int number;
  final SenseElement sense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final tags = <JMDictTag>[
      ...?sense.fields,
      ...?sense.miscellaneous,
      ...?sense.dialects,
    ];
    final restrictions = [
      ...?sense.kanjiRestrictions,
      ...?sense.readingRestrictions,
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 28,
            child: Text('$number.', style: theme.textTheme.bodyLarge),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                if (sense.partOfSpeeches case final parts?)
                  Text(
                    parts.map((part) => part.description).join(' · '),
                    style: muted?.copyWith(fontStyle: FontStyle.italic),
                  ),
                if (sense.glossaries.isNotEmpty)
                  Text(glossaryLine(sense), style: theme.textTheme.bodyLarge),
                if (tags.isNotEmpty)
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final tag in tags)
                        TagLabel(capitalize(tag.description)),
                    ],
                  ),
                if (restrictions.isNotEmpty)
                  Text('Only for ${restrictions.join(', ')}', style: muted),
                for (final remark in sense.information ?? const <String>{})
                  Text(capitalize(remark), style: muted),
                for (final source
                    in sense.languageSources ?? const <SenseLanguageSource>{})
                  Text(_describeSource(source), style: muted),
                if (sense.crossReferences case final references?)
                  _References(label: 'See also', references: references),
                if (sense.antonyms case final antonyms?)
                  _References(label: 'Antonym', references: antonyms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _describeSource(SenseLanguageSource source) {
    final origin = StringBuffer('From ${source.language.description}');
    if (source.source != null) origin.write(' "${source.source}"');
    if (source.type == SourceLanguageType.part) origin.write(' (in part)');
    if (source.isWasei) origin.write(', coined in Japan');
    return origin.toString();
  }
}

/// Words another entry can be found with, as tappable chips.
class _References extends StatelessWidget {
  const _References({required this.label, required this.references});

  final String label;
  final Set<String> references;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text('$label:', style: Theme.of(context).textTheme.bodySmall),
      for (final reference in references)
        ActionChip(
          label: Text(reference, locale: japanese),
          visualDensity: VisualDensity.compact,
          onPressed: () =>
              Navigator.pop(context, crossReferenceKeyword(reference)),
        ),
    ],
  );
}
