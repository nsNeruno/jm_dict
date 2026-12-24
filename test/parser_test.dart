import 'package:flutter_test/flutter_test.dart';
import 'package:jm_dict/src/import/importer.dart';
import 'package:jm_dict/src/import/parser.dart';
import 'package:xml/xml_events.dart';

import 'support.dart';

List<ParsedEntry> parse(String xml, {JMdictParser? parser}) {
  final entries = <ParsedEntry>[];
  final target = parser ?? JMdictParser(onEntry: entries.add);
  parseEvents(
    xml,
    entityMapping: const JMdictEntityMapping(),
  ).forEach(target.add);
  return entries;
}

void main() {
  late final List<ParsedEntry> entries;
  late final JMdictParser parser;

  ParsedEntry entry(int sequence) =>
      entries.singleWhere((entry) => entry.sequence == sequence);

  setUpAll(() {
    final collected = <ParsedEntry>[];
    parser = JMdictParser(onEntry: collected.add);
    parse(sampleFile.readAsStringSync(), parser: parser);
    entries = collected;
  });

  test('reads every entry in file order', () {
    expect([for (final entry in entries) entry.sequence], sampleIds);
    expect(parser.sawRoot, isTrue);
  });

  test('reads the creation date of the file', () {
    expect(parser.dictionaryDate, '2021-09-17');
  });

  test('reads kanji elements with their information and priorities', () {
    final eat = entry(Sample.eat);
    expect([for (final kanji in eat.kanji) kanji.element], ['食べる', '喰べる']);
    expect(eat.kanji[0].priorities, ['ichi1', 'news2', 'nf25']);
    expect(eat.kanji[0].information, isEmpty);
    // &iK; resolves to its own name rather than to its description.
    expect(eat.kanji[1].information, ['iK']);
  });

  test('reads reading elements', () {
    final dog = entry(Sample.dog);
    expect([for (final reading in dog.readings) reading.element], ['いぬ', 'イヌ']);
    expect(dog.readings[0].noKanji, isFalse);
    expect(dog.readings[1].noKanji, isTrue);
    expect(dog.readings[0].priorities, ['ichi1', 'news1', 'nf03']);

    final fistSized = entry(Sample.fistSized);
    expect(fistSized.readings[0].restrictions, isEmpty);
    expect(fistSized.readings[1].restrictions, ['拳大']);

    expect(entry(2395610).readings.single.information, ['ik']);
  });

  test('reads the coded values of a sense as codes', () {
    final eat = entry(Sample.eat).senses.first;
    expect(eat.partsOfSpeech, ['v1', 'vt']);

    final omoroi = entry(Sample.omoroi).senses.first;
    expect(omoroi.partsOfSpeech, ['adj-i']);
    expect(omoroi.dialects, ['ksb']);
    expect(omoroi.crossReferences, ['面白い・1']);

    expect(entry(Sample.searchCriteria).senses.first.fields, ['comp']);
    expect(entry(Sample.tea).senses.first.miscellaneous, ['pol']);
  });

  test('reads restrictions, antonyms and remarks of a sense', () {
    expect(entry(2777070).senses.first.kanjiRestrictions, ['八つ子']);
    expect(entry(2395720).senses[1].readingRestrictions, ['ホルド']);
    expect(entry(2839270).senses.single.antonyms, ['オフレコ']);
    expect(entry(1021980).senses.single.information, ['also written as 伊蘭']);
  });

  test('reads glossaries with their language and type', () {
    final eat = entry(Sample.eat);
    final first = eat.senses.first.glosses.single;
    expect(first.text, 'to eat');
    expect(first.language, 'eng');
    expect(first.type, isNull);

    final languages = {
      for (final sense in eat.senses)
        for (final gloss in sense.glosses) gloss.language,
    };
    expect(languages, {
      'eng', 'dut', 'fre', 'ger', 'hun', 'rus', 'slv', 'spa', 'swe', //
    });

    final literal = entry(2581090).senses.single.glosses[1];
    expect(literal.text, 'divorce drama');
    expect(literal.type, 'lit');
  });

  test('reads loanword sources', () {
    final partial = entry(1053260).senses.first.languageSources;
    expect(partial, hasLength(2));
    expect(partial[0].language, 'rus');
    expect(partial[0].text, 'kombinat');
    expect(partial[0].partial, isTrue);
    expect(partial[0].wasei, isFalse);
    expect(partial[1].language, 'eng');

    // <lsource xml:lang="ger"/> names a language without a word.
    final empty = entry(2445420).senses.single.languageSources.single;
    expect(empty.language, 'ger');
    expect(empty.text, isNull);

    final wasei = entry(2451740).senses.single.languageSources.single;
    expect(wasei.language, 'eng');
    expect(wasei.text, 'poem-er');
    expect(wasei.wasei, isTrue);
    expect(wasei.partial, isFalse);
  });

  test('decodes the predefined XML entities', () {
    final parsed = parse(
      '<JMdict><entry><ent_seq>1</ent_seq><r_ele><reb>あ</reb></r_ele>'
      '<sense><pos>&n;</pos><gloss>R&amp;D &lt;x&gt; &#x41;</gloss></sense>'
      '</entry></JMdict>',
    ).single;
    expect(parsed.senses.single.glosses.single.text, 'R&D <x> A');
    expect(parsed.senses.single.partsOfSpeech, ['n']);
  });

  test('keeps <pri> text inside a glossary', () {
    final parsed = parse(
      '<JMdict><entry><ent_seq>1</ent_seq><r_ele><reb>あ</reb></r_ele>'
      '<sense><gloss>big <pri>dog</pri> house</gloss></sense>'
      '</entry></JMdict>',
    ).single;
    expect(parsed.senses.single.glosses.single.text, 'big dog house');
  });

  test('skips empty glossaries', () {
    final parsed = parse(
      '<JMdict><entry><ent_seq>1</ent_seq><r_ele><reb>あ</reb></r_ele>'
      '<sense><gloss xml:lang="spa"></gloss><gloss>a</gloss></sense>'
      '</entry></JMdict>',
    ).single;
    expect(parsed.senses.single.glosses.single.text, 'a');
  });

  group('a document arriving in pieces', () {
    /// Everything the parser read from an entry, for comparing two parses.
    List<Object?> describe(ParsedEntry entry) => [
      entry.sequence,
      for (final kanji in entry.kanji)
        [kanji.element, kanji.information, kanji.priorities],
      for (final reading in entry.readings)
        [
          reading.element,
          reading.noKanji,
          reading.restrictions,
          reading.information,
          reading.priorities,
        ],
      for (final sense in entry.senses)
        [
          sense.kanjiRestrictions,
          sense.readingRestrictions,
          sense.crossReferences,
          sense.antonyms,
          sense.partsOfSpeech,
          sense.fields,
          sense.miscellaneous,
          sense.information,
          sense.dialects,
          for (final source in sense.languageSources)
            [source.text, source.language, source.partial, source.wasei],
          for (final gloss in sense.glosses)
            [gloss.text, gloss.language, gloss.type],
        ],
    ];

    Iterable<String> pieces(String text, int size) sync* {
      // Cut between code points, as a UTF-8 decoder would.
      final runes = text.runes.toList();
      for (var start = 0; start < runes.length; start += size) {
        final end = start + size;
        yield String.fromCharCodes(
          runes,
          start,
          end < runes.length ? end : runes.length,
        );
      }
    }

    Future<List<ParsedEntry>> parsePieces(Iterable<String> pieces) async {
      final collected = <ParsedEntry>[];
      final parser = JMdictParser(onEntry: collected.add);
      await for (final events in dictionaryEvents(
        Stream.fromIterable(pieces),
      )) {
        events.forEach(parser.add);
      }
      return collected;
    }

    test('decodes an entity that is cut in two', () async {
      final parsed = await parsePieces([
        '<JMdict><entry><ent_seq>1</ent_seq><r_ele><reb>あ</reb></r_ele>'
            '<sense><pos>&n',
        ';</pos><pos>&',
        'vs;</pos><gloss>R&am',
        'p;D</gloss></sense></entry></JMdict>',
      ]);
      final sense = parsed.single.senses.single;
      expect(sense.partsOfSpeech, ['n', 'vs']);
      expect(sense.glosses.single.text, 'R&D');
    });

    test('reads the same entries however the document is cut', () async {
      final document = sampleFile.readAsStringSync();
      final expected = entries.map(describe).toList();
      // With a size of 1 every entity, tag and attribute is cut everywhere.
      for (final size in [1, 2, 3, 7, 64, 4096]) {
        final parsed = await parsePieces(pieces(document, size));
        expect(
          parsed.map(describe).toList(),
          expected,
          reason: 'pieces of $size characters',
        );
      }
    });
  });

  group('priorityScore', () {
    test('uses the best frequency ranking', () {
      expect(priorityScore(['ichi1', 'news1', 'nf03', 'nf10']), 3);
    });

    test('ranks common entries without a ranking after ranked ones', () {
      expect(priorityScore(['spec1']), 50);
      expect(priorityScore(['news2', 'spec2']), 50);
    });

    test('ranks second-tier entries before unlisted ones', () {
      expect(priorityScore(['ichi2']), 70);
      expect(priorityScore([]), 99);
      expect(priorityScore(['unknown']), 99);
    });
  });

  test('isCommonPriority follows the "(P)" rule of EDICT', () {
    expect(isCommonPriority(['news1']), isTrue);
    expect(isCommonPriority(['spec2']), isTrue);
    expect(isCommonPriority(['news2', 'ichi2', 'gai2', 'nf30']), isFalse);
    expect(isCommonPriority([]), isFalse);
  });
}
