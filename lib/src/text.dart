import 'package:kana_kit/kana_kit.dart';

const KanaKit _kanaKit = KanaKit();

/// The script a character of a keyword belongs to, as far as searching is
/// concerned.
enum Script {
  /// Hiragana, katakana and the long vowel mark.
  kana,

  /// An ASCII letter, or a character that is only used between ASCII letters
  /// in romaji (`'` and `-`).
  latin,

  /// Everything else: kanji, digits, punctuation, other alphabets.
  ///
  /// Characters of this kind are matched literally against the written forms
  /// of an entry.
  other,
}

const int _apostrophe = 0x27;
const int _hyphen = 0x2D;
const int _longVowelMark = 0x30FC;

bool _isAsciiLetter(int rune) => rune >= 0x61 && rune <= 0x7A;

/// Whether [rune] is a hiragana or katakana character or the long vowel mark.
///
/// The middle dot (`・`) is not kana: JMdict uses it as a separator in both
/// written forms and readings, so it has to match literally.
bool isKana(int rune) =>
    (rune >= 0x3041 && rune <= 0x3096) ||
    (rune >= 0x309D && rune <= 0x309F) ||
    (rune >= 0x30A1 && rune <= 0x30FA) ||
    (rune >= 0x30FD && rune <= 0x30FF) ||
    rune == _longVowelMark;

/// Whether [rune] is a kanji, including the iteration mark `々` and the
/// ideographic marks `〆` and `〇`.
bool isKanji(int rune) =>
    (rune >= 0x4E00 && rune <= 0x9FFF) ||
    (rune >= 0x3400 && rune <= 0x4DBF) ||
    (rune >= 0xF900 && rune <= 0xFAFF) ||
    (rune >= 0x20000 && rune <= 0x323AF) ||
    (rune >= 0x3005 && rune <= 0x3007);

/// Whether [text] contains a kana or kanji character.
bool containsJapanese(String text) =>
    text.runes.any((rune) => isKana(rune) || isKanji(rune));

/// Whether [text] contains a kana character.
bool containsKana(String text) => text.runes.any(isKana);

/// Folds [text] into the form the `normalized` columns of the database hold.
///
/// Katakana becomes hiragana, full-width ASCII becomes plain ASCII and letters
/// become lower case, so that `ドイツ語`, `どいつ語`, `ＣＤ` and `cd` can be
/// compared without caring how they were typed.
String foldText(String text) {
  final buffer = StringBuffer();
  for (final rune in text.runes) {
    buffer.writeCharCode(_foldRune(rune));
  }
  return buffer.toString().toLowerCase();
}

int _foldRune(int rune) {
  // Katakana letters, which sit 0x60 above their hiragana counterparts.
  if (rune >= 0x30A1 && rune <= 0x30F6) return rune - 0x60;
  // Katakana iteration marks.
  if (rune == 0x30FD || rune == 0x30FE) return rune - 0x60;
  return _foldWidth(rune);
}

int _foldWidth(int rune) {
  // Full-width ASCII.
  if (rune >= 0xFF01 && rune <= 0xFF5E) return rune - 0xFEE0;
  // Ideographic space.
  if (rune == 0x3000) return 0x20;
  return rune;
}

/// Replaces full-width ASCII characters in [text] by their plain
/// counterparts and leaves everything else, including letter case, as it is.
///
/// This is the form a keyword is compared with glossaries in.
String foldWidth(String text) =>
    String.fromCharCodes(text.runes.map(_foldWidth));

/// Returns the lower-case Hepburn romanisation of a kana [reading], without
/// the apostrophes that separate `n` from a following vowel.
///
/// Dropping the apostrophe lets `shinyou` find `しんよう`, at the price of
/// also finding `しにょう`.
String toRomaji(String reading) =>
    _kanaKit.toRomaji(reading).toLowerCase().replaceAll("'", '');

/// Prepares a keyword typed in romaji for a comparison with [toRomaji].
String foldRomaji(String keyword) =>
    keyword.toLowerCase().replaceAll(RegExp(r"['\s]"), '');

/// Whether a folded [keyword] can be a word typed in romaji, i.e. consists of
/// ASCII letters, spaces, apostrophes and hyphens only, with at least one
/// letter.
bool isRomajiCandidate(String keyword) {
  var hasLetter = false;
  for (final rune in keyword.runes) {
    if (_isAsciiLetter(rune)) {
      hasLetter = true;
    } else if (rune != _apostrophe && rune != _hyphen && rune != 0x20) {
      return false;
    }
  }
  return hasLetter;
}

/// A run of characters of the same [Script] inside a keyword.
class Segment {
  /// Creates a segment.
  const Segment(this.script, this.text);

  /// The script every character of [text] belongs to.
  final Script script;

  /// The characters of the run.
  final String text;

  @override
  String toString() => '$script($text)';
}

Script _scriptOf(int rune, {required bool afterLatin}) {
  if (isKana(rune)) return Script.kana;
  if (_isAsciiLetter(rune)) return Script.latin;
  // Apostrophes and hyphens belong to a romaji word they appear in, as in
  // "shin'you" or "ra-men".
  if (afterLatin && (rune == _apostrophe || rune == _hyphen)) {
    return Script.latin;
  }
  return Script.other;
}

/// Splits a folded [keyword] into runs of the same [Script].
List<Segment> segment(String keyword) {
  final segments = <Segment>[];
  final buffer = StringBuffer();
  Script? current;
  for (final rune in keyword.runes) {
    final script = _scriptOf(rune, afterLatin: current == Script.latin);
    if (script != current && buffer.isNotEmpty) {
      segments.add(Segment(current!, buffer.toString()));
      buffer.clear();
    }
    current = script;
    buffer.writeCharCode(rune);
  }
  if (buffer.isNotEmpty) {
    segments.add(Segment(current!, buffer.toString()));
  }
  return segments;
}

/// Converts the romaji runs of a folded [keyword] to hiragana and merges
/// neighbouring runs of the same script.
///
/// `hige男` becomes `[kana(ひげ), other(男)]` and `kamisatoけ` becomes
/// `[kana(かみさとけ)]`. A run that is not valid romaji, such as the `t` of
/// `tシャツ`, is kept as it is and treated as [Script.other], because written
/// forms may contain Latin letters.
List<Segment> segmentJapanese(String keyword) {
  final merged = <Segment>[];
  for (final part in segment(keyword)) {
    var script = part.script;
    var text = part.text;
    if (script == Script.latin) {
      final kana = _kanaKit.toHiragana(text);
      if (kana.runes.every(isKana)) {
        script = Script.kana;
        text = kana;
      } else {
        script = Script.other;
      }
    }
    if (merged.isNotEmpty && merged.last.script == script) {
      merged[merged.length - 1] = Segment(script, merged.last.text + text);
    } else {
      merged.add(Segment(script, text));
    }
  }
  return merged;
}

/// Escapes the characters that have a special meaning in a SQL `LIKE`
/// pattern, for use with `ESCAPE '\'`.
String escapeLike(String text) =>
    text.replaceAllMapped(RegExp(r'[\\%_]'), (match) => '\\${match[0]}');
