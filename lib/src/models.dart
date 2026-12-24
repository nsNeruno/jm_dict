import 'enums.dart';

/// The priority markers that make an element "common", i.e. marked "(P)" in
/// the EDICT files.
const Set<ReadingPriority> _commonPriorities = {
  ReadingPriority.news1,
  ReadingPriority.ichi1,
  ReadingPriority.spec1,
  ReadingPriority.spec2,
  ReadingPriority.gai1,
};

bool _isCommon(Set<ReadingPriority>? priorities) =>
    priorities != null && priorities.any(_commonPriorities.contains);

/// A written form of an entry that uses at least one non-kana character
/// (`<k_ele>`).
///
/// The kanji element, or in its absence, the reading element, is
/// the defining component of each entry.
/// The overwhelming majority of entries will have a single kanji
/// element associated with a word in Japanese. Where there are
/// multiple kanji elements within an entry, they will be orthographical
/// variants of the same word, either using variations in okurigana, or
/// alternative and equivalent kanji. Common "mis-spellings" may be
/// included, provided they are associated with appropriate information
/// fields. Synonyms are not included; they may be indicated in the
/// cross-reference field associated with the sense element.
///
/// Quoted from the JMdict DTD.
class KanjiElement {
  /// Creates a kanji element.
  const KanjiElement({
    required this.element,
    this.information,
    this.priorities,
    this.frequencyOfUseRanking,
  });

  /// The word or short phrase itself (`<keb>`).
  ///
  /// This element will contain a word or short phrase in Japanese
  /// which is written using at least one non-kana character (usually kanji,
  /// but can be other characters). The valid characters are
  /// kanji, kana, related characters such as chouon and kurikaeshi, and
  /// in exceptional cases, letters from other alphabets.
  ///
  /// Quoted from the JMdict DTD.
  final String element;

  /// Unusual aspects of the orthography of [element], such as an okurigana
  /// irregularity (`<ke_inf>`), or `null` when there are none.
  final Set<KanjiInfo>? information;

  /// The word-frequency references [element] appears in (`<ke_pri>`), or
  /// `null` when it appears in none.
  ///
  /// Records information about the relative priority of the entry, and consist
  /// of codes indicating the word appears in various references which
  /// can be taken as an indication of the frequency with which the word
  /// is used. This field is intended for use either by applications which
  /// want to concentrate on entries of a particular priority, or to
  /// generate subset files.
  ///
  /// Quoted from the JMdict DTD.
  final Set<ReadingPriority>? priorities;

  /// The frequency-of-use ranking of [element], or `null` when [priorities]
  /// does not contain [ReadingPriority.nf].
  ///
  /// `1` stands for the 500 most used words of the "wordfreq" file, `2` for
  /// the next 500, and so on up to `48`.
  final int? frequencyOfUseRanking;

  /// Whether this written form is common, i.e. marked "(P)" in the EDICT
  /// files.
  ///
  /// That is the case when [priorities] contains [ReadingPriority.news1],
  /// [ReadingPriority.ichi1], [ReadingPriority.spec1], [ReadingPriority.spec2]
  /// or [ReadingPriority.gai1].
  bool get isCommon => _isCommon(priorities);

  /// Returns [element].
  @override
  String toString() => element;
}

/// A reading of an entry in kana (`<r_ele>`).
///
/// The reading element typically contains the valid readings
/// of the word(s) in the kanji element using modern kanadzukai.
/// Where there are multiple reading elements, they will typically be
/// alternative readings of the kanji element. In the absence of a
/// kanji element, i.e. in the case of a word or phrase written
/// entirely in kana, these elements will define the entry.
///
/// Quoted from the JMdict DTD.
class ReadingElement {
  /// Creates a reading element.
  const ReadingElement({
    required this.element,
    required this.romaji,
    this.readingRestrictions,
    this.information,
    this.priorities,
    this.frequencyOfUseRanking,
    this.noKanji = false,
  });

  /// The reading itself (`<reb>`).
  ///
  /// This element content is restricted to kana and related
  /// characters such as chouon and kurikaeshi. Kana usage will be
  /// consistent between the keb and reb elements; e.g. if the
  /// [KanjiElement.element] contains katakana, so too will the
  /// [ReadingElement.element].
  ///
  /// Quoted from the JMdict DTD.
  final String element;

  /// The Hepburn romanisation of [element], in lower case.
  ///
  /// It is produced when the dictionary is imported and is what a romaji
  /// keyword is compared with. Long vowels are spelled out, so `ラーメン`
  /// becomes `raamen` and `とうきょう` becomes `toukyou`.
  final String romaji;

  /// The [KanjiElement.element]s this reading applies to (`<re_restr>`), or
  /// `null` when it applies to all kanji elements of the entry.
  ///
  /// This element is used to indicate when the reading only applies
  /// to a subset of the keb elements in the entry. In its absence, all
  /// readings apply to all kanji elements. The contents of this element
  /// must exactly match those of one of the keb elements.
  ///
  /// Quoted from the JMdict DTD.
  final Set<String>? readingRestrictions;

  /// Unusual aspects of the reading (`<re_inf>`), or `null` when there are
  /// none.
  final Set<ReadingInfo>? information;

  /// The word-frequency references [element] appears in (`<re_pri>`), or
  /// `null` when it appears in none.
  ///
  /// See [KanjiElement.priorities].
  final Set<ReadingPriority>? priorities;

  /// The frequency-of-use ranking of [element], or `null` when [priorities]
  /// does not contain [ReadingPriority.nf].
  ///
  /// See [KanjiElement.frequencyOfUseRanking].
  final int? frequencyOfUseRanking;

  /// Whether [element] cannot be regarded as a true reading of the kanji
  /// (`<re_nokanji>`).
  ///
  /// This element, which will usually have a null value, indicates
  /// that the reb, while associated with the keb, cannot be regarded
  /// as a true reading of the kanji. It is typically used for words
  /// such as foreign place names, gairaigo which can be in kanji or
  /// katakana, etc.
  ///
  /// Quoted from the JMdict DTD. It is `false` when the file does not carry
  /// the element.
  final bool noKanji;

  /// Whether this reading is common, see [KanjiElement.isCommon].
  bool get isCommon => _isCommon(priorities);

  /// The romaji reading of this element.
  @Deprecated('Use romaji instead')
  String get toRomaji => romaji;

  /// Returns [element].
  @override
  String toString() => element;
}

/// The source word of a loanword (`<lsource>`).
///
/// This element records the information about the source
/// language(s) of a loan-word/gairaigo. If the source language is other
/// than English, the language is indicated by the
/// [SenseLanguageSource.language] attribute.
/// The element value (if any) is the source word or phrase.
///
/// Quoted from the JMdict DTD.
class SenseLanguageSource {
  /// Creates a loanword source.
  const SenseLanguageSource({
    required this.languageCode,
    this.source,
    this.type = SourceLanguageType.full,
    this.isWasei = false,
  });

  /// The source word or phrase, or `null` when JMdict only records the
  /// language the word was borrowed from.
  final String? source;

  /// The three-letter ISO 639-2/B code of the language the word was borrowed
  /// from, e.g. `ger`.
  ///
  /// It is `eng` when the file does not state a language.
  final String languageCode;

  /// The language the word was borrowed from.
  ///
  /// Defines the language(s) from which
  /// a loanword is drawn. It will be coded using the three-letter language
  /// code from the ISO 639-2 standard. When absent, the value
  /// [SenseLanguage.eng] (i.e. English) is the default value. The
  /// bibliographic (B) codes are used.
  ///
  /// Quoted from the JMdict DTD. It is [SenseLanguage.und] when this version
  /// of the package does not know [languageCode].
  SenseLanguage get language =>
      SenseLanguage.fromCode(languageCode) ?? SenseLanguage.und;

  /// Whether [source] fully or partially describes the source of the
  /// loanword (`ls_type`).
  final SourceLanguageType type;

  /// Whether the Japanese word has been constructed from words of the source
  /// language rather than borrowed from an actual phrase of it (`ls_wasei`).
  ///
  /// Most commonly used to indicate "waseieigo".
  final bool isWasei;

  /// Returns the language code followed by [source], e.g. `(ger) Arbeit`.
  @override
  String toString() =>
      source == null ? '($languageCode)' : '($languageCode) $source';
}

/// A target-language word or phrase equivalent to the Japanese word
/// (`<gloss>`).
///
/// Within each sense will be one or more "glosses", i.e.
/// target-language words or phrases which are equivalents to the
/// Japanese word. This element would normally be present, however it
/// may be omitted in entries which are purely for a cross-reference.
///
/// Quoted from the JMdict DTD.
class SenseGlossary {
  /// Creates a glossary.
  const SenseGlossary({
    required this.text,
    required this.languageCode,
    this.type,
  });

  /// The words or phrase of the glossary.
  final String text;

  /// The three-letter ISO 639-2/B code of the language [text] is written in,
  /// e.g. `eng`.
  final String languageCode;

  /// The language [text] is written in.
  ///
  /// It is [SenseLanguage.und] when this version of the package does not know
  /// [languageCode].
  SenseLanguage get language =>
      SenseLanguage.fromCode(languageCode) ?? SenseLanguage.und;

  /// The particular kind of this glossary (`g_type`), or `null` for a plain
  /// translation.
  final GlossaryType? type;

  /// Returns the language code followed by [text], e.g. `eng dog`.
  @override
  String toString() => '$languageCode $text';
}

/// One meaning of an entry (`<sense>`).
///
/// The sense element will record the translational equivalent
/// of the Japanese word, plus other related information. Where there
/// are several distinctly different meanings of the word, multiple
/// sense elements will be employed.
///
/// Quoted from the JMdict DTD. In the multilingual JMdict file every sense
/// holds glossaries of a single language, and only the English senses carry
/// [partOfSpeeches], [fields], [miscellaneous] and [dialects].
class SenseElement {
  /// Creates a sense.
  const SenseElement({
    required this.glossaries,
    this.kanjiRestrictions,
    this.readingRestrictions,
    this.crossReferences,
    this.antonyms,
    this.partOfSpeeches,
    this.fields,
    this.miscellaneous,
    this.information,
    this.languageSources,
    this.dialects,
  });

  /// The [KanjiElement.element]s this sense is restricted to (`<stagk>`), or
  /// `null` when it applies to all of them.
  final Set<String>? kanjiRestrictions;

  /// The [ReadingElement.element]s this sense is restricted to (`<stagr>`),
  /// or `null` when it applies to all of them.
  final Set<String>? readingRestrictions;

  /// Entries with a similar or related meaning (`<xref>`), or `null` when
  /// there are none.
  ///
  /// This element is used to indicate a cross-reference to another
  /// entry with a similar or related meaning or sense. The content of
  /// this element is typically a [KanjiElement.element] or
  /// [ReadingElement.element] element in another entry. In some
  /// cases a [KanjiElement.element] will be followed by a
  /// [ReadingElement.element] and/or a sense number to provide
  /// a precise target for the cross-reference. Where this happens, a JIS
  /// "centre-dot" (0x2126) is placed between the components of the
  /// cross-reference. The target [KanjiElement.element] or
  /// [ReadingElement.element] must not contain a centre-dot.
  ///
  /// Quoted from the JMdict DTD.
  final Set<String>? crossReferences;

  /// Entries that are antonyms of this sense (`<ant>`), or `null` when there
  /// are none.
  ///
  /// The content of each item matches a [KanjiElement.element] or
  /// [ReadingElement.element] of another entry.
  final Set<String>? antonyms;

  /// The parts of speech of this sense (`<pos>`), or `null` when the file
  /// states none.
  final Set<PartOfSpeech>? partOfSpeeches;

  /// The fields of application of this sense (`<field>`), or `null` when it
  /// is of general application.
  final Set<SenseField>? fields;

  /// Whether this sense is of general application, i.e. has no [fields].
  bool get isGeneral => fields?.isNotEmpty != true;

  /// Other relevant information about this sense (`<misc>`), or `null` when
  /// there is none.
  final Set<SenseMiscellaneous>? miscellaneous;

  /// Free-text remarks about this sense (`<s_inf>`), or `null` when there are
  /// none.
  ///
  /// The sense-information elements provided for additional
  /// information to be recorded about a [SenseElement]. Typical usage would
  /// be to indicate such things as level of currency of a sense, the
  /// regional variations, etc.
  ///
  /// Quoted from the JMdict DTD.
  final Set<String>? information;

  /// The source words this loanword was taken from (`<lsource>`), or `null`
  /// when the sense is not a loanword.
  final Set<SenseLanguageSource>? languageSources;

  /// The regional dialects this sense is associated with (`<dial>`), or
  /// `null` when there are none.
  final Set<Dialect>? dialects;

  /// The translations of this sense, in the order of the file.
  ///
  /// It is empty for the rare senses that only hold a cross-reference.
  final Set<SenseGlossary> glossaries;
}

/// A word or phrase of the dictionary (`<entry>`).
///
/// Entries consist of kanji elements, reading elements,
/// general information and sense elements. Each entry must have at
/// least one reading element and one sense element. Others are optional.
///
/// Quoted from the JMdict DTD.
class JMDictEntry {
  /// Creates an entry.
  const JMDictEntry({
    required this.entrySequence,
    required this.readingElements,
    required this.senseElements,
    this.kanjiElements,
  });

  /// The unique sequence number of the entry (`<ent_seq>`).
  final int entrySequence;

  /// The written forms of the entry that use non-kana characters, or `null`
  /// when the word is written in kana only.
  final Set<KanjiElement>? kanjiElements;

  /// The readings of the entry. There is always at least one.
  final Set<ReadingElement> readingElements;

  /// The meanings of the entry.
  ///
  /// There is always at least one, unless the search asked for glossary
  /// languages the entry has no sense in.
  final Set<SenseElement> senseElements;

  /// Whether any written form or reading of the entry is common, see
  /// [KanjiElement.isCommon].
  bool get isCommon =>
      readingElements.any((element) => element.isCommon) ||
      (kanjiElements?.any((element) => element.isCommon) ?? false);

  /// Returns the first written form and reading, e.g. `検索 (けんさく)`.
  @override
  String toString() {
    final reading = readingElements.isEmpty ? null : readingElements.first;
    final kanji = kanjiElements == null || kanjiElements!.isEmpty
        ? null
        : kanjiElements!.first;
    if (kanji == null) {
      return '${reading ?? entrySequence}';
    }
    return reading == null ? '$kanji' : '$kanji ($reading)';
  }
}
