import 'package:flutter_test/flutter_test.dart';
import 'package:jm_dict/src/text.dart';

void main() {
  group('foldText', () {
    test('turns katakana into hiragana', () {
      expect(foldText('ケンサク'), 'けんさく');
      expect(foldText('ラーメン'), 'らーめん');
      expect(foldText('ヴァイオリン'), 'ゔぁいおりん');
    });

    test('keeps kanji and hiragana', () {
      expect(foldText('食べ物'), '食べ物');
    });

    test('makes full-width ASCII plain and lower case', () {
      expect(foldText('Ｔシャツ'), 'tしゃつ');
      expect(foldText('ＣＤ-ＲＯＭ'), 'cd-rom');
      expect(foldText('Hund'), 'hund');
    });
  });

  test('foldWidth keeps the letter case', () {
    expect(foldWidth('ＣＤ　Player'), 'CD Player');
    expect(foldWidth('Ärger'), 'Ärger');
  });

  group('romaji', () {
    test('toRomaji spells long vowels out and drops apostrophes', () {
      expect(toRomaji('けんさく'), 'kensaku');
      expect(toRomaji('ラーメン'), 'raamen');
      expect(toRomaji('とうきょう'), 'toukyou');
      expect(toRomaji('しんよう'), 'shinyou');
    });

    test('foldRomaji drops spaces and apostrophes', () {
      expect(foldRomaji("Shin'you"), 'shinyou');
      expect(foldRomaji('oyasumi nasai'), 'oyasuminasai');
    });

    test('isRomajiCandidate accepts ASCII words only', () {
      expect(isRomajiCandidate('kensaku'), isTrue);
      expect(isRomajiCandidate("shin'you"), isTrue);
      expect(isRomajiCandidate('to eat'), isTrue);
      expect(isRomajiCandidate('100%'), isFalse);
      expect(isRomajiCandidate('äpfel'), isFalse);
      expect(isRomajiCandidate('けんさく'), isFalse);
      expect(isRomajiCandidate('-'), isFalse);
    });
  });

  group('script detection', () {
    test('containsJapanese', () {
      expect(containsJapanese('dog'), isFalse);
      expect(containsJapanese('собака'), isFalse);
      expect(containsJapanese('hige男'), isTrue);
      expect(containsJapanese('けんさく'), isTrue);
      expect(containsJapanese('時々'), isTrue);
    });

    test('the middle dot is neither kana nor kanji', () {
      expect(isKana('・'.runes.single), isFalse);
      expect(isKanji('・'.runes.single), isFalse);
      expect(isKana('ー'.runes.single), isTrue);
    });
  });

  String describe(List<Segment> segments) => segments.join(' ');

  group('segment', () {
    test('splits a keyword into runs of the same script', () {
      expect(describe(segment('hige男')), 'Script.latin(hige) Script.other(男)');
      expect(
        describe(segment('食べmono')),
        'Script.other(食) Script.kana(べ) Script.latin(mono)',
      );
    });

    test('keeps apostrophes and hyphens inside a romaji run', () {
      expect(describe(segment("shin'you")), "Script.latin(shin'you)");
      expect(describe(segment('ra-men')), 'Script.latin(ra-men)');
      expect(describe(segment('-')), 'Script.other(-)');
    });
  });

  group('segmentJapanese', () {
    test('converts romaji runs to hiragana', () {
      expect(
        describe(segmentJapanese('hige男')),
        'Script.kana(ひげ) Script.other(男)',
      );
    });

    test('merges converted romaji with neighbouring kana', () {
      expect(describe(segmentJapanese('kamisatoけ')), 'Script.kana(かみさとけ)');
      expect(
        describe(segmentJapanese('食べmono')),
        'Script.other(食) Script.kana(べもの)',
      );
    });

    test('keeps Latin runs that are not romaji as they are', () {
      expect(
        describe(segmentJapanese('tしゃつ')),
        'Script.other(t) Script.kana(しゃつ)',
      );
      expect(
        describe(segmentJapanese('cdぷれーやー')),
        'Script.other(cd) Script.kana(ぷれーやー)',
      );
    });
  });

  test('escapeLike escapes the LIKE wildcards', () {
    expect(escapeLike('100%'), r'100\%');
    expect(escapeLike('a_b'), r'a\_b');
    expect(escapeLike(r'a\b'), r'a\\b');
    expect(escapeLike('犬'), '犬');
  });
}
