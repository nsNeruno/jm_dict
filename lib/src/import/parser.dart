import 'package:xml/xml.dart' show XmlDefaultEntityMapping;
import 'package:xml/xml_events.dart';

/// Resolves the entities of the JMdict DTD (`&n;`, `&v5k;`, …) to their own
/// name instead of to their description.
///
/// The name is the code the rest of the package works with, and the
/// description of every code is already part of the enums.
class JMdictEntityMapping extends XmlDefaultEntityMapping {
  /// Creates the mapping.
  const JMdictEntityMapping() : super.xml();

  @override
  String? decodeEntity(String input) => super.decodeEntity(input) ?? input;
}

/// Turns the text of a JMdict file, arriving in pieces, into XML events.
///
/// A text node that is cut in two by the end of a piece arrives as two text
/// events. Decoding each of them on its own would leave an entity that sits
/// on the cut, `&n` followed by `;`, undecoded. `normalizeEvents` joins the
/// raw pieces of a text node first and decodes the whole.
Stream<List<XmlEvent>> dictionaryEvents(Stream<String> text) => text
    .toXmlEvents(entityMapping: const JMdictEntityMapping())
    .normalizeEvents();

/// A `<k_ele>` as read from the file.
class ParsedKanji {
  /// The `<keb>` text.
  String element = '';

  /// The `<ke_inf>` codes.
  final List<String> information = [];

  /// The `<ke_pri>` codes.
  final List<String> priorities = [];
}

/// An `<r_ele>` as read from the file.
class ParsedReading {
  /// The `<reb>` text.
  String element = '';

  /// Whether `<re_nokanji>` is present.
  bool noKanji = false;

  /// The `<re_restr>` values.
  final List<String> restrictions = [];

  /// The `<re_inf>` codes.
  final List<String> information = [];

  /// The `<re_pri>` codes.
  final List<String> priorities = [];
}

/// A `<gloss>` as read from the file.
class ParsedGloss {
  /// Creates a parsed glossary.
  ParsedGloss({required this.text, required this.language, this.type});

  /// The glossary text.
  final String text;

  /// The `xml:lang` attribute, `eng` when absent.
  final String language;

  /// The `g_type` attribute.
  final String? type;
}

/// An `<lsource>` as read from the file.
class ParsedLanguageSource {
  /// Creates a parsed loanword source.
  ParsedLanguageSource({
    required this.language,
    required this.partial,
    required this.wasei,
    this.text,
  });

  /// The source word or phrase, `null` when the element is empty.
  final String? text;

  /// The `xml:lang` attribute, `eng` when absent.
  final String language;

  /// Whether `ls_type` is `part`.
  final bool partial;

  /// Whether `ls_wasei` is present.
  final bool wasei;
}

/// A `<sense>` as read from the file.
class ParsedSense {
  /// The `<stagk>` values.
  final List<String> kanjiRestrictions = [];

  /// The `<stagr>` values.
  final List<String> readingRestrictions = [];

  /// The `<xref>` values.
  final List<String> crossReferences = [];

  /// The `<ant>` values.
  final List<String> antonyms = [];

  /// The `<pos>` codes.
  final List<String> partsOfSpeech = [];

  /// The `<field>` codes.
  final List<String> fields = [];

  /// The `<misc>` codes.
  final List<String> miscellaneous = [];

  /// The `<s_inf>` values.
  final List<String> information = [];

  /// The `<dial>` codes.
  final List<String> dialects = [];

  /// The `<lsource>` elements.
  final List<ParsedLanguageSource> languageSources = [];

  /// The `<gloss>` elements.
  final List<ParsedGloss> glosses = [];
}

/// An `<entry>` as read from the file.
class ParsedEntry {
  /// The `<ent_seq>` number, `null` when it is missing or not a number.
  int? sequence;

  /// The `<k_ele>` elements.
  final List<ParsedKanji> kanji = [];

  /// The `<r_ele>` elements.
  final List<ParsedReading> readings = [];

  /// The `<sense>` elements.
  final List<ParsedSense> senses = [];
}

/// Turns the XML events of a JMdict file into [ParsedEntry]s.
///
/// Feed it every event in document order with [add]. It calls [onEntry] each
/// time an `<entry>` is complete. The events have to come from
/// [dictionaryEvents], or from parsing the whole document at once.
class JMdictParser {
  /// Creates a parser that reports every completed entry to [onEntry].
  JMdictParser({required this.onEntry});

  /// Called with every completed entry.
  final void Function(ParsedEntry entry) onEntry;

  /// The date of the `JMdict created: yyyy-MM-dd` comment, once it was seen.
  String? dictionaryDate;

  /// Whether the `<JMdict>` root element was seen.
  bool sawRoot = false;

  static final RegExp _createdPattern = RegExp(
    r'JMdict created:\s*(\d{4}-\d{2}-\d{2})',
  );

  final StringBuffer _text = StringBuffer();
  ParsedEntry? _entry;
  ParsedKanji? _kanji;
  ParsedReading? _reading;
  ParsedSense? _sense;
  List<XmlEventAttribute> _attributes = const [];

  /// Consumes the next [event] of the document.
  void add(XmlEvent event) {
    if (event is XmlTextEvent) {
      _text.write(event.value);
    } else if (event is XmlStartElementEvent) {
      _start(event);
    } else if (event is XmlEndElementEvent) {
      _end(event.name);
    } else if (event is XmlCDATAEvent) {
      _text.write(event.value);
    } else if (event is XmlCommentEvent) {
      final match = _createdPattern.firstMatch(event.value);
      if (match != null) dictionaryDate = match[1];
    }
  }

  void _start(XmlStartElementEvent event) {
    final name = event.name;
    // <pri> highlights words inside a <gloss> and is part of its text.
    if (name != 'pri') _text.clear();
    switch (name) {
      case 'JMdict':
        sawRoot = true;
      case 'entry':
        _entry = ParsedEntry();
      case 'k_ele':
        _entry?.kanji.add(_kanji = ParsedKanji());
      case 'r_ele':
        _entry?.readings.add(_reading = ParsedReading());
      case 'sense':
        _entry?.senses.add(_sense = ParsedSense());
      case 'gloss' || 'lsource':
        _attributes = event.attributes;
    }
    if (event.isSelfClosing) _end(name);
  }

  String? _attribute(String name) {
    for (final attribute in _attributes) {
      if (attribute.name == name) return attribute.value;
    }
    return null;
  }

  void _end(String name) {
    final text = _text.toString();
    switch (name) {
      case 'ent_seq':
        _entry?.sequence = int.tryParse(text.trim());
      case 'keb':
        _kanji?.element = text;
      case 'ke_inf':
        _kanji?.information.add(text);
      case 'ke_pri':
        _kanji?.priorities.add(text);
      case 'k_ele':
        _kanji = null;
      case 'reb':
        _reading?.element = text;
      case 're_nokanji':
        _reading?.noKanji = true;
      case 're_restr':
        _reading?.restrictions.add(text);
      case 're_inf':
        _reading?.information.add(text);
      case 're_pri':
        _reading?.priorities.add(text);
      case 'r_ele':
        _reading = null;
      case 'stagk':
        _sense?.kanjiRestrictions.add(text);
      case 'stagr':
        _sense?.readingRestrictions.add(text);
      case 'xref':
        _sense?.crossReferences.add(text);
      case 'ant':
        _sense?.antonyms.add(text);
      case 'pos':
        _sense?.partsOfSpeech.add(text);
      case 'field':
        _sense?.fields.add(text);
      case 'misc':
        _sense?.miscellaneous.add(text);
      case 's_inf':
        _sense?.information.add(text);
      case 'dial':
        _sense?.dialects.add(text);
      case 'lsource':
        _sense?.languageSources.add(
          ParsedLanguageSource(
            text: text.isEmpty ? null : text,
            language: _attribute('xml:lang') ?? 'eng',
            partial: _attribute('ls_type') == 'part',
            wasei: _attribute('ls_wasei') != null,
          ),
        );
      case 'gloss':
        if (text.isNotEmpty) {
          _sense?.glosses.add(
            ParsedGloss(
              text: text,
              language: _attribute('xml:lang') ?? 'eng',
              type: _attribute('g_type'),
            ),
          );
        }
      case 'sense':
        _sense = null;
      case 'entry':
        final entry = _entry;
        _entry = null;
        if (entry != null) onEntry(entry);
      case 'pri':
        // Keep the text collected so far, it belongs to the enclosing gloss.
        return;
    }
    _text.clear();
  }
}
