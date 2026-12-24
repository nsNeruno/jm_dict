import 'package:flutter/material.dart';
import 'package:jm_dict/jm_dict.dart';

/// The languages JMdict has glossaries in.
const List<SenseLanguage> glossaryLanguages = [
  SenseLanguage.eng,
  SenseLanguage.dut,
  SenseLanguage.fre,
  SenseLanguage.ger,
  SenseLanguage.hun,
  SenseLanguage.rus,
  SenseLanguage.slv,
  SenseLanguage.spa,
  SenseLanguage.swe,
];

/// Lets the text engine pick Japanese glyphs for characters that Chinese and
/// Japanese share.
const Locale japanese = Locale('ja');

/// Formats [number] with thousands separators, e.g. `192,856`.
String formatCount(int number) => number.toString().replaceAllMapped(
  RegExp(r'\B(?=(\d{3})+$)'),
  (match) => ',',
);

/// Formats [date] as `yyyy-MM-dd`.
String formatDate(DateTime date) =>
    '${date.year}-${'${date.month}'.padLeft(2, '0')}-'
    '${'${date.day}'.padLeft(2, '0')}';

/// Returns [text] with its first letter in upper case.
String capitalize(String text) =>
    text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);

/// The keyword that finds the target of a cross-reference.
///
/// JMdict writes cross-references as `彼・かれ・1`: a written form, optionally
/// followed by a reading and a sense number.
String crossReferenceKeyword(String reference) => reference.split('・').first;

/// The names of the options of [JMDictMatchMode].
String matchModeLabel(JMDictMatchMode mode) => switch (mode) {
  JMDictMatchMode.contains => 'Contains',
  JMDictMatchMode.startsWith => 'Starts with',
  JMDictMatchMode.exact => 'Exact',
};

/// The names of the options of [JMDictSort].
String sortLabel(JMDictSort sort) => switch (sort) {
  JMDictSort.relevance => 'Best match',
  JMDictSort.frequency => 'Most used',
  JMDictSort.reading => 'Reading',
  JMDictSort.entrySequence => 'Entry number',
};

/// The glossaries of [sense] on one line, with their type where they have
/// one, e.g. `problematic divorce; divorce drama (literally)`.
String glossaryLine(SenseElement sense) => sense.glossaries
    .map(
      (glossary) => glossary.type == null
          ? glossary.text
          : '${glossary.text} (${glossary.type!.description})',
    )
    .join('; ');

/// A small outlined label, used for the tags of an entry.
class TagLabel extends StatelessWidget {
  const TagLabel(this.text, {super.key, this.highlighted = false});

  final String text;

  /// Whether to fill the label with the accent colour.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: highlighted ? colors.primaryContainer : null,
        border: highlighted ? null : Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: highlighted
              ? colors.onPrimaryContainer
              : colors.onSurfaceVariant,
        ),
      ),
    );
  }
}
