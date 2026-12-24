// The values below mirror the entity codes of the JMdict DTD, with `-`
// written as `_`. Several codes differ only in letter case (`ik`/`iK`),
// so they cannot be turned into lowerCamelCase names.
// ignore_for_file: constant_identifier_names

/// @docImport 'models.dart';
///
/// The coded values of the JMdict file.
library;

/// A coded value of the JMdict file.
///
/// JMdict tags kanji, readings and senses with short entity codes such as
/// `v5k` or `ksb`. Every enum of this library that stands for such a code
/// implements this interface, so user interfaces can list or label them
/// without knowing the concrete type.
abstract interface class JMDictTag {
  /// The entity code as written in the JMdict file, e.g. `adj-na`.
  ///
  /// The name of the enum value is the same text with `-` replaced by `_`.
  String get code;

  /// The English explanation of [code] given by the JMdict DTD.
  String get description;
}

/// Regional dialect a [SenseElement] is associated with (`<dial>`).
enum Dialect implements JMDictTag {
  /// Brazilian.
  bra('bra', 'Brazilian'),

  /// Hokkaido-ben.
  hob('hob', 'Hokkaido-ben'),

  /// Kansai-ben.
  ksb('ksb', 'Kansai-ben'),

  /// Kantou-ben.
  ktb('ktb', 'Kantou-ben'),

  /// Kyoto-ben.
  kyb('kyb', 'Kyoto-ben'),

  /// Kyuushuu-ben.
  kyu('kyu', 'Kyuushuu-ben'),

  /// Nagano-ben.
  nab('nab', 'Nagano-ben'),

  /// Osaka-ben.
  osb('osb', 'Osaka-ben'),

  /// Ryuukyuu-ben.
  rkb('rkb', 'Ryuukyuu-ben'),

  /// Touhoku-ben.
  thb('thb', 'Touhoku-ben'),

  /// Tosa-ben.
  tsb('tsb', 'Tosa-ben'),

  /// Tsugaru-ben.
  tsug('tsug', 'Tsugaru-ben');

  const Dialect(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, Dialect> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [Dialect] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static Dialect? fromCode(String code) => _byCode[code];
}

/// Field of application of a [SenseElement] (`<field>`).
///
/// A sense without any field is of general application.
enum SenseField implements JMDictTag {
  /// Agriculture.
  agric('agric', 'agriculture'),

  /// Anatomy.
  anat('anat', 'anatomy'),

  /// Archeology.
  archeol('archeol', 'archeology'),

  /// Architecture.
  archit('archit', 'architecture'),

  /// Art, aesthetics.
  art('art', 'art, aesthetics'),

  /// Astronomy.
  astron('astron', 'astronomy'),

  /// Audiovisual.
  audvid('audvid', 'audiovisual'),

  /// Aviation.
  aviat('aviat', 'aviation'),

  /// Baseball.
  baseb('baseb', 'baseball'),

  /// Biochemistry.
  biochem('biochem', 'biochemistry'),

  /// Biology.
  biol('biol', 'biology'),

  /// Botany.
  bot('bot', 'botany'),

  /// Boxing.
  boxing('boxing', 'boxing'),

  /// Buddhism.
  Buddh('Buddh', 'Buddhism'),

  /// Business.
  bus('bus', 'business'),

  /// Card games.
  cards('cards', 'card games'),

  /// Chemistry.
  chem('chem', 'chemistry'),

  /// Chinese mythology.
  chmyth('chmyth', 'Chinese mythology'),

  /// Christianity.
  Christn('Christn', 'Christianity'),

  /// Civil engineering.
  civeng('civeng', 'civil engineering'),

  /// Clothing.
  cloth('cloth', 'clothing'),

  /// Computing.
  comp('comp', 'computing'),

  /// Crystallography.
  cryst('cryst', 'crystallography'),

  /// Dentistry.
  dent('dent', 'dentistry'),

  /// Ecology.
  ecol('ecol', 'ecology'),

  /// Economics.
  econ('econ', 'economics'),

  /// Electricity, elec. eng.
  elec('elec', 'electricity, elec. eng.'),

  /// Electronics.
  electr('electr', 'electronics'),

  /// Embryology.
  embryo('embryo', 'embryology'),

  /// Engineering.
  engr('engr', 'engineering'),

  /// Entomology.
  ent('ent', 'entomology'),

  /// Figure skating.
  figskt('figskt', 'figure skating'),

  /// Film.
  film('film', 'film'),

  /// Finance.
  finc('finc', 'finance'),

  /// Fishing.
  fish('fish', 'fishing'),

  /// Food, cooking.
  food('food', 'food, cooking'),

  /// Gardening, horticulture.
  gardn('gardn', 'gardening, horticulture'),

  /// Genetics.
  genet('genet', 'genetics'),

  /// Geography.
  geogr('geogr', 'geography'),

  /// Geology.
  geol('geol', 'geology'),

  /// Geometry.
  geom('geom', 'geometry'),

  /// Go (game).
  go('go', 'go (game)'),

  /// Golf.
  golf('golf', 'golf'),

  /// Grammar.
  gramm('gramm', 'grammar'),

  /// Greek mythology.
  grmyth('grmyth', 'Greek mythology'),

  /// Hanafuda.
  hanaf('hanaf', 'hanafuda'),

  /// Horse racing.
  horse('horse', 'horse racing'),

  /// Internet.
  internet('internet', 'Internet'),

  /// Japanese mythology.
  jpmyth('jpmyth', 'Japanese mythology'),

  /// Kabuki.
  kabuki('kabuki', 'kabuki'),

  /// Law.
  law('law', 'law'),

  /// Linguistics.
  ling('ling', 'linguistics'),

  /// Logic.
  logic('logic', 'logic'),

  /// Martial arts.
  MA('MA', 'martial arts'),

  /// Mahjong.
  mahj('mahj', 'mahjong'),

  /// Manga.
  manga('manga', 'manga'),

  /// Mathematics.
  math('math', 'mathematics'),

  /// Mechanical engineering.
  mech('mech', 'mechanical engineering'),

  /// Medicine.
  med('med', 'medicine'),

  /// Meteorology.
  met('met', 'meteorology'),

  /// Military.
  mil('mil', 'military'),

  /// Mineralogy.
  min('min', 'mineralogy'),

  /// Mining.
  mining('mining', 'mining'),

  /// Motorsport.
  motor('motor', 'motorsport'),

  /// Music.
  music('music', 'music'),

  /// Noh.
  noh('noh', 'noh'),

  /// Ornithology.
  ornith('ornith', 'ornithology'),

  /// Paleontology.
  paleo('paleo', 'paleontology'),

  /// Pathology.
  pathol('pathol', 'pathology'),

  /// Pharmacy.
  pharm('pharm', 'pharmacy'),

  /// Philosophy.
  phil('phil', 'philosophy'),

  /// Photography.
  photo('photo', 'photography'),

  /// Physics.
  physics('physics', 'physics'),

  /// Physiology.
  physiol('physiol', 'physiology'),

  /// Politics.
  politics('politics', 'politics'),

  /// Printing.
  print('print', 'printing'),

  /// Professional wrestling.
  prowres('prowres', 'professional wrestling'),

  /// Psychiatry.
  psy('psy', 'psychiatry'),

  /// Psychoanalysis.
  psyanal('psyanal', 'psychoanalysis'),

  /// Psychology.
  psych('psych', 'psychology'),

  /// Railway.
  rail('rail', 'railway'),

  /// Roman mythology.
  rommyth('rommyth', 'Roman mythology'),

  /// Shinto.
  Shinto('Shinto', 'Shinto'),

  /// Shogi.
  shogi('shogi', 'shogi'),

  /// Skiing.
  ski('ski', 'skiing'),

  /// Sports.
  sports('sports', 'sports'),

  /// Statistics.
  stat('stat', 'statistics'),

  /// Stock market.
  stockm('stockm', 'stock market'),

  /// Sumo.
  sumo('sumo', 'sumo'),

  /// Surgery.
  surg('surg', 'surgery'),

  /// Telecommunications.
  telec('telec', 'telecommunications'),

  /// Trademark.
  tradem('tradem', 'trademark'),

  /// Television.
  tv('tv', 'television'),

  /// Veterinary terms.
  vet('vet', 'veterinary terms'),

  /// Video games.
  vidg('vidg', 'video games'),

  /// Zoology.
  zool('zool', 'zoology');

  const SenseField(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, SenseField> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [SenseField] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static SenseField? fromCode(String code) => _byCode[code];
}

/// Unusual aspect of the orthography of a [KanjiElement] (`<ke_inf>`).
enum KanjiInfo implements JMDictTag {
  /// Ateji (phonetic) reading.
  ateji('ateji', 'ateji (phonetic) reading'),

  /// Word containing irregular kana usage.
  ik('ik', 'word containing irregular kana usage'),

  /// Word containing irregular kanji usage.
  iK('iK', 'word containing irregular kanji usage'),

  /// Irregular okurigana usage.
  io('io', 'irregular okurigana usage'),

  /// Word containing out-dated kanji or kanji usage.
  oK('oK', 'word containing out-dated kanji or kanji usage'),

  /// Rarely-used kanji form.
  rK('rK', 'rarely-used kanji form'),

  /// Search-only kanji form.
  sK('sK', 'search-only kanji form');

  const KanjiInfo(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, KanjiInfo> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [KanjiInfo] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static KanjiInfo? fromCode(String code) => _byCode[code];
}

/// Other relevant information about a [SenseElement] (`<misc>`), such as
/// its register or the kind of name it stands for.
enum SenseMiscellaneous implements JMDictTag {
  /// Abbreviation.
  abbr('abbr', 'abbreviation'),

  /// Archaism.
  arch('arch', 'archaism'),

  /// Character.
  char('char', 'character'),

  /// Children's language.
  chn('chn', 'children\'s language'),

  /// Colloquialism.
  col('col', 'colloquialism'),

  /// Company name.
  company('company', 'company name'),

  /// Creature.
  creat('creat', 'creature'),

  /// Dated term.
  dated('dated', 'dated term'),

  /// Deity.
  dei('dei', 'deity'),

  /// Derogatory.
  derog('derog', 'derogatory'),

  /// Document.
  doc('doc', 'document'),

  /// Euphemistic.
  euph('euph', 'euphemistic'),

  /// Event.
  ev('ev', 'event'),

  /// Familiar language.
  fam('fam', 'familiar language'),

  /// Female term or language.
  fem('fem', 'female term or language'),

  /// Fiction.
  fict('fict', 'fiction'),

  /// Formal or literary term.
  form('form', 'formal or literary term'),

  /// Given name or forename, gender not specified.
  given('given', 'given name or forename, gender not specified'),

  /// Group.
  group('group', 'group'),

  /// Historical term.
  hist('hist', 'historical term'),

  /// Honorific or respectful (sonkeigo) language.
  hon('hon', 'honorific or respectful (sonkeigo) language'),

  /// Humble (kenjougo) language.
  hum('hum', 'humble (kenjougo) language'),

  /// Idiomatic expression.
  id('id', 'idiomatic expression'),

  /// Jocular, humorous term.
  joc('joc', 'jocular, humorous term'),

  /// Legend.
  leg('leg', 'legend'),

  /// Manga slang.
  m_sl('m-sl', 'manga slang'),

  /// Male term or language.
  male('male', 'male term or language'),

  /// Mythology.
  myth('myth', 'mythology'),

  /// Internet slang.
  net_sl('net-sl', 'Internet slang'),

  /// Object.
  obj('obj', 'object'),

  /// Obsolete term.
  obs('obs', 'obsolete term'),

  /// Obscure term.
  obsc('obsc', 'obscure term'),

  /// Onomatopoeic or mimetic word.
  on_mim('on-mim', 'onomatopoeic or mimetic word'),

  /// Organization name.
  organization('organization', 'organization name'),

  /// Other.
  oth('oth', 'other'),

  /// Full name of a particular person.
  person('person', 'full name of a particular person'),

  /// Place name.
  place('place', 'place name'),

  /// Poetical term.
  poet('poet', 'poetical term'),

  /// Polite (teineigo) language.
  pol('pol', 'polite (teineigo) language'),

  /// Product name.
  product('product', 'product name'),

  /// Proverb.
  proverb('proverb', 'proverb'),

  /// Quotation.
  quote('quote', 'quotation'),

  /// Rare.
  rare('rare', 'rare'),

  /// Religion.
  relig('relig', 'religion'),

  /// Sensitive.
  sens('sens', 'sensitive'),

  /// Service.
  serv('serv', 'service'),

  /// Ship name.
  ship('ship', 'ship name'),

  /// Slang.
  sl('sl', 'slang'),

  /// Railway station.
  station('station', 'railway station'),

  /// Family or surname.
  surname('surname', 'family or surname'),

  /// Word usually written using kana alone.
  uk('uk', 'word usually written using kana alone'),

  /// Unclassified name.
  unclass('unclass', 'unclassified name'),

  /// Vulgar expression or word.
  vulg('vulg', 'vulgar expression or word'),

  /// Work of art, literature, music, etc. name.
  work('work', 'work of art, literature, music, etc. name'),

  /// Rude or X-rated term (not displayed in educational software).
  X('X', 'rude or X-rated term (not displayed in educational software)'),

  /// Yojijukugo.
  yoji('yoji', 'yojijukugo');

  const SenseMiscellaneous(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, SenseMiscellaneous> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [SenseMiscellaneous] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static SenseMiscellaneous? fromCode(String code) => _byCode[code];
}

/// Part of speech of a [SenseElement] (`<pos>`).
enum PartOfSpeech implements JMDictTag {
  /// Noun or verb acting prenominally.
  adj_f('adj-f', 'noun or verb acting prenominally'),

  /// Adjective (keiyoushi).
  adj_i('adj-i', 'adjective (keiyoushi)'),

  /// Adjective (keiyoushi) - yoi/ii class.
  adj_ix('adj-ix', 'adjective (keiyoushi) - yoi/ii class'),

  /// 'kari' adjective (archaic).
  adj_kari('adj-kari', '\'kari\' adjective (archaic)'),

  /// 'ku' adjective (archaic).
  adj_ku('adj-ku', '\'ku\' adjective (archaic)'),

  /// Adjectival nouns or quasi-adjectives (keiyodoshi).
  adj_na('adj-na', 'adjectival nouns or quasi-adjectives (keiyodoshi)'),

  /// Archaic/formal form of na-adjective.
  adj_nari('adj-nari', 'archaic/formal form of na-adjective'),

  /// Nouns which may take the genitive case particle 'no'.
  adj_no('adj-no', 'nouns which may take the genitive case particle \'no\''),

  /// Pre-noun adjectival (rentaishi).
  adj_pn('adj-pn', 'pre-noun adjectival (rentaishi)'),

  /// 'shiku' adjective (archaic).
  adj_shiku('adj-shiku', '\'shiku\' adjective (archaic)'),

  /// 'taru' adjective.
  adj_t('adj-t', '\'taru\' adjective'),

  /// Adverb (fukushi).
  adv('adv', 'adverb (fukushi)'),

  /// Adverb taking the 'to' particle.
  adv_to('adv-to', 'adverb taking the \'to\' particle'),

  /// Auxiliary.
  aux('aux', 'auxiliary'),

  /// Auxiliary adjective.
  aux_adj('aux-adj', 'auxiliary adjective'),

  /// Auxiliary verb.
  aux_v('aux-v', 'auxiliary verb'),

  /// Conjunction.
  conj('conj', 'conjunction'),

  /// Copula.
  cop('cop', 'copula'),

  /// Counter.
  ctr('ctr', 'counter'),

  /// Expressions (phrases, clauses, etc.).
  exp('exp', 'expressions (phrases, clauses, etc.)'),

  /// Interjection (kandoushi).
  int('int', 'interjection (kandoushi)'),

  /// Noun (common) (futsuumeishi).
  n('n', 'noun (common) (futsuumeishi)'),

  /// Adverbial noun (fukushitekimeishi).
  n_adv('n-adv', 'adverbial noun (fukushitekimeishi)'),

  /// Proper noun.
  n_pr('n-pr', 'proper noun'),

  /// Noun, used as a prefix.
  n_pref('n-pref', 'noun, used as a prefix'),

  /// Noun, used as a suffix.
  n_suf('n-suf', 'noun, used as a suffix'),

  /// Noun (temporal) (jisoumeishi).
  n_t('n-t', 'noun (temporal) (jisoumeishi)'),

  /// Numeric.
  num('num', 'numeric'),

  /// Pronoun.
  pn('pn', 'pronoun'),

  /// Prefix.
  pref('pref', 'prefix'),

  /// Particle.
  prt('prt', 'particle'),

  /// Suffix.
  suf('suf', 'suffix'),

  /// Unclassified.
  unc('unc', 'unclassified'),

  /// Verb unspecified.
  v_unspec('v-unspec', 'verb unspecified'),

  /// Ichidan verb.
  v1('v1', 'Ichidan verb'),

  /// Ichidan verb - kureru special class.
  v1_s('v1-s', 'Ichidan verb - kureru special class'),

  /// Nidan verb with 'u' ending (archaic).
  v2a_s('v2a-s', 'Nidan verb with \'u\' ending (archaic)'),

  /// Nidan verb (upper class) with 'bu' ending (archaic).
  v2b_k('v2b-k', 'Nidan verb (upper class) with \'bu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'bu' ending (archaic).
  v2b_s('v2b-s', 'Nidan verb (lower class) with \'bu\' ending (archaic)'),

  /// Nidan verb (upper class) with 'dzu' ending (archaic).
  v2d_k('v2d-k', 'Nidan verb (upper class) with \'dzu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'dzu' ending (archaic).
  v2d_s('v2d-s', 'Nidan verb (lower class) with \'dzu\' ending (archaic)'),

  /// Nidan verb (upper class) with 'gu' ending (archaic).
  v2g_k('v2g-k', 'Nidan verb (upper class) with \'gu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'gu' ending (archaic).
  v2g_s('v2g-s', 'Nidan verb (lower class) with \'gu\' ending (archaic)'),

  /// Nidan verb (upper class) with 'hu/fu' ending (archaic).
  v2h_k('v2h-k', 'Nidan verb (upper class) with \'hu/fu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'hu/fu' ending (archaic).
  v2h_s('v2h-s', 'Nidan verb (lower class) with \'hu/fu\' ending (archaic)'),

  /// Nidan verb (upper class) with 'ku' ending (archaic).
  v2k_k('v2k-k', 'Nidan verb (upper class) with \'ku\' ending (archaic)'),

  /// Nidan verb (lower class) with 'ku' ending (archaic).
  v2k_s('v2k-s', 'Nidan verb (lower class) with \'ku\' ending (archaic)'),

  /// Nidan verb (upper class) with 'mu' ending (archaic).
  v2m_k('v2m-k', 'Nidan verb (upper class) with \'mu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'mu' ending (archaic).
  v2m_s('v2m-s', 'Nidan verb (lower class) with \'mu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'nu' ending (archaic).
  v2n_s('v2n-s', 'Nidan verb (lower class) with \'nu\' ending (archaic)'),

  /// Nidan verb (upper class) with 'ru' ending (archaic).
  v2r_k('v2r-k', 'Nidan verb (upper class) with \'ru\' ending (archaic)'),

  /// Nidan verb (lower class) with 'ru' ending (archaic).
  v2r_s('v2r-s', 'Nidan verb (lower class) with \'ru\' ending (archaic)'),

  /// Nidan verb (lower class) with 'su' ending (archaic).
  v2s_s('v2s-s', 'Nidan verb (lower class) with \'su\' ending (archaic)'),

  /// Nidan verb (upper class) with 'tsu' ending (archaic).
  v2t_k('v2t-k', 'Nidan verb (upper class) with \'tsu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'tsu' ending (archaic).
  v2t_s('v2t-s', 'Nidan verb (lower class) with \'tsu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'u' ending and 'we' conjugation (archaic).
  v2w_s(
    'v2w-s',
    'Nidan verb (lower class) with \'u\' ending and \'we\' conjugation (archaic)',
  ),

  /// Nidan verb (upper class) with 'yu' ending (archaic).
  v2y_k('v2y-k', 'Nidan verb (upper class) with \'yu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'yu' ending (archaic).
  v2y_s('v2y-s', 'Nidan verb (lower class) with \'yu\' ending (archaic)'),

  /// Nidan verb (lower class) with 'zu' ending (archaic).
  v2z_s('v2z-s', 'Nidan verb (lower class) with \'zu\' ending (archaic)'),

  /// Yodan verb with 'bu' ending (archaic).
  v4b('v4b', 'Yodan verb with \'bu\' ending (archaic)'),

  /// Yodan verb with 'gu' ending (archaic).
  v4g('v4g', 'Yodan verb with \'gu\' ending (archaic)'),

  /// Yodan verb with 'hu/fu' ending (archaic).
  v4h('v4h', 'Yodan verb with \'hu/fu\' ending (archaic)'),

  /// Yodan verb with 'ku' ending (archaic).
  v4k('v4k', 'Yodan verb with \'ku\' ending (archaic)'),

  /// Yodan verb with 'mu' ending (archaic).
  v4m('v4m', 'Yodan verb with \'mu\' ending (archaic)'),

  /// Yodan verb with 'nu' ending (archaic).
  v4n('v4n', 'Yodan verb with \'nu\' ending (archaic)'),

  /// Yodan verb with 'ru' ending (archaic).
  v4r('v4r', 'Yodan verb with \'ru\' ending (archaic)'),

  /// Yodan verb with 'su' ending (archaic).
  v4s('v4s', 'Yodan verb with \'su\' ending (archaic)'),

  /// Yodan verb with 'tsu' ending (archaic).
  v4t('v4t', 'Yodan verb with \'tsu\' ending (archaic)'),

  /// Godan verb - -aru special class.
  v5aru('v5aru', 'Godan verb - -aru special class'),

  /// Godan verb with 'bu' ending.
  v5b('v5b', 'Godan verb with \'bu\' ending'),

  /// Godan verb with 'gu' ending.
  v5g('v5g', 'Godan verb with \'gu\' ending'),

  /// Godan verb with 'ku' ending.
  v5k('v5k', 'Godan verb with \'ku\' ending'),

  /// Godan verb - Iku/Yuku special class.
  v5k_s('v5k-s', 'Godan verb - Iku/Yuku special class'),

  /// Godan verb with 'mu' ending.
  v5m('v5m', 'Godan verb with \'mu\' ending'),

  /// Godan verb with 'nu' ending.
  v5n('v5n', 'Godan verb with \'nu\' ending'),

  /// Godan verb with 'ru' ending.
  v5r('v5r', 'Godan verb with \'ru\' ending'),

  /// Godan verb with 'ru' ending (irregular verb).
  v5r_i('v5r-i', 'Godan verb with \'ru\' ending (irregular verb)'),

  /// Godan verb with 'su' ending.
  v5s('v5s', 'Godan verb with \'su\' ending'),

  /// Godan verb with 'tsu' ending.
  v5t('v5t', 'Godan verb with \'tsu\' ending'),

  /// Godan verb with 'u' ending.
  v5u('v5u', 'Godan verb with \'u\' ending'),

  /// Godan verb with 'u' ending (special class).
  v5u_s('v5u-s', 'Godan verb with \'u\' ending (special class)'),

  /// Godan verb - Uru old class verb (old form of Eru).
  v5uru('v5uru', 'Godan verb - Uru old class verb (old form of Eru)'),

  /// Intransitive verb.
  vi('vi', 'intransitive verb'),

  /// Kuru verb - special class.
  vk('vk', 'Kuru verb - special class'),

  /// Irregular nu verb.
  vn('vn', 'irregular nu verb'),

  /// Irregular ru verb, plain form ends with -ri.
  vr('vr', 'irregular ru verb, plain form ends with -ri'),

  /// Noun or participle which takes the aux. verb suru.
  vs('vs', 'noun or participle which takes the aux. verb suru'),

  /// Su verb - precursor to the modern suru.
  vs_c('vs-c', 'su verb - precursor to the modern suru'),

  /// Suru verb - included.
  vs_i('vs-i', 'suru verb - included'),

  /// Suru verb - special class.
  vs_s('vs-s', 'suru verb - special class'),

  /// Transitive verb.
  vt('vt', 'transitive verb'),

  /// Ichidan verb - zuru verb (alternative form of -jiru verbs).
  vz('vz', 'Ichidan verb - zuru verb (alternative form of -jiru verbs)');

  const PartOfSpeech(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, PartOfSpeech> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [PartOfSpeech] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static PartOfSpeech? fromCode(String code) => _byCode[code];
}

/// Unusual aspect of a [ReadingElement] (`<re_inf>`).
enum ReadingInfo implements JMDictTag {
  /// Gikun (meaning as reading) or jukujikun (special kanji reading).
  gikun(
    'gikun',
    'gikun (meaning as reading) or jukujikun (special kanji reading)',
  ),

  /// Word containing irregular kana usage.
  ik('ik', 'word containing irregular kana usage'),

  /// Out-dated or obsolete kana usage.
  ok('ok', 'out-dated or obsolete kana usage'),

  /// Rarely used kana form.
  rk('rk', 'rarely used kana form'),

  /// Search-only kana form.
  sk('sk', 'search-only kana form'),

  /// Word usually written using kanji alone.
  uK('uK', 'word usually written using kanji alone');

  const ReadingInfo(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, ReadingInfo> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [ReadingInfo] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static ReadingInfo? fromCode(String code) => _byCode[code];
}

/// Language of a [SenseGlossary] or of the source word of a loanword
/// ([SenseLanguageSource]), as a three-letter ISO 639-2/B code.
///
/// JMdict writes glossaries in [eng], [dut], [fre], [ger], [hun], [rus],
/// [slv], [spa] and [swe]. The other values only occur as the source
/// language of loanwords.
enum SenseLanguage implements JMDictTag {
  /// English.
  eng('eng', 'English'),

  /// Dutch.
  dut('dut', 'Dutch'),

  /// French.
  fre('fre', 'French'),

  /// German.
  ger('ger', 'German'),

  /// Hungarian.
  hun('hun', 'Hungarian'),

  /// Russian.
  rus('rus', 'Russian'),

  /// Slovenian.
  slv('slv', 'Slovenian'),

  /// Spanish.
  spa('spa', 'Spanish'),

  /// Swedish.
  swe('swe', 'Swedish'),

  /// Afrikaans.
  afr('afr', 'Afrikaans'),

  /// Ainu.
  ain('ain', 'Ainu'),

  /// Albanian.
  alb('alb', 'Albanian'),

  /// Algonquian languages.
  alg('alg', 'Algonquian languages'),

  /// Amharic.
  amh('amh', 'Amharic'),

  /// Arabic.
  ara('ara', 'Arabic'),

  /// Armenian.
  arm('arm', 'Armenian'),

  /// Mapudungun.
  arn('arn', 'Mapudungun'),

  /// Azerbaijani.
  aze('aze', 'Azerbaijani'),

  /// Bengali.
  ben('ben', 'Bengali'),

  /// Bantu languages.
  bnt('bnt', 'Bantu languages'),

  /// Breton.
  bre('bre', 'Breton'),

  /// Bulgarian.
  bul('bul', 'Bulgarian'),

  /// Burmese.
  bur('bur', 'Burmese'),

  /// Chinese.
  chi('chi', 'Chinese'),

  /// Chinook jargon.
  chn('chn', 'Chinook jargon'),

  /// Czech.
  cze('cze', 'Czech'),

  /// Danish.
  dan('dan', 'Danish'),

  /// Divehi.
  div('div', 'Divehi'),

  /// Esperanto.
  epo('epo', 'Esperanto'),

  /// Estonian.
  est('est', 'Estonian'),

  /// Filipino.
  fil('fil', 'Filipino'),

  /// Finnish.
  fin('fin', 'Finnish'),

  /// Georgian.
  geo('geo', 'Georgian'),

  /// Galician.
  glg('glg', 'Galician'),

  /// Ancient Greek.
  grc('grc', 'Ancient Greek'),

  /// Modern Greek.
  gre('gre', 'Modern Greek'),

  /// Hawaiian.
  haw('haw', 'Hawaiian'),

  /// Hebrew.
  heb('heb', 'Hebrew'),

  /// Hindi.
  hin('hin', 'Hindi'),

  /// Icelandic.
  ice('ice', 'Icelandic'),

  /// Indonesian.
  ind('ind', 'Indonesian'),

  /// Italian.
  ita('ita', 'Italian'),

  /// Kazakh.
  kaz('kaz', 'Kazakh'),

  /// Khmer.
  khm('khm', 'Khmer'),

  /// Kirghiz.
  kir('kir', 'Kirghiz'),

  /// Korean.
  kor('kor', 'Korean'),

  /// Kurdish.
  kur('kur', 'Kurdish'),

  /// Lao.
  lao('lao', 'Lao'),

  /// Latin.
  lat('lat', 'Latin'),

  /// Lithuanian.
  lit('lit', 'Lithuanian'),

  /// Malayalam.
  mal('mal', 'Malayalam'),

  /// Maori.
  mao('mao', 'Maori'),

  /// Maasai.
  mas('mas', 'Maasai'),

  /// Malay.
  may('may', 'Malay'),

  /// Malagasy.
  mlg('mlg', 'Malagasy'),

  /// Manchu.
  mnc('mnc', 'Manchu'),

  /// Moldavian.
  mol('mol', 'Moldavian'),

  /// Mongolian.
  mon('mon', 'Mongolian'),

  /// Nepali.
  nep('nep', 'Nepali'),

  /// Norwegian.
  nor('nor', 'Norwegian'),

  /// Persian.
  per('per', 'Persian'),

  /// Polish.
  pol('pol', 'Polish'),

  /// Portuguese.
  por('por', 'Portuguese'),

  /// Romanian.
  rum('rum', 'Romanian'),

  /// Sanskrit.
  san('san', 'Sanskrit'),

  /// Serbo-Croatian.
  scr('scr', 'Serbo-Croatian'),

  /// Slovak.
  slo('slo', 'Slovak'),

  /// Samoan.
  smo('smo', 'Samoan'),

  /// Somali.
  som('som', 'Somali'),

  /// Southern Sotho.
  sot('sot', 'Southern Sotho'),

  /// Swahili.
  swa('swa', 'Swahili'),

  /// Tahitian.
  tah('tah', 'Tahitian'),

  /// Tamil.
  tam('tam', 'Tamil'),

  /// Tajik.
  tgk('tgk', 'Tajik'),

  /// Tagalog.
  tgl('tgl', 'Tagalog'),

  /// Thai.
  tha('tha', 'Thai'),

  /// Tibetan.
  tib('tib', 'Tibetan'),

  /// Turkmen.
  tuk('tuk', 'Turkmen'),

  /// Turkish.
  tur('tur', 'Turkish'),

  /// Ukrainian.
  ukr('ukr', 'Ukrainian'),

  /// Urdu.
  urd('urd', 'Urdu'),

  /// Uzbek.
  uzb('uzb', 'Uzbek'),

  /// Vietnamese.
  vie('vie', 'Vietnamese'),

  /// Yiddish.
  yid('yid', 'Yiddish'),

  /// Undetermined.
  ///
  /// Stands in for a language code this version of the package does not
  /// know. The code itself is still available as
  /// [SenseGlossary.languageCode] and [SenseLanguageSource.languageCode].
  und('und', 'Undetermined');

  const SenseLanguage(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, SenseLanguage> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [SenseLanguage] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static SenseLanguage? fromCode(String code) => _byCode[code];
}

/// Whether a [SenseLanguageSource] describes the whole loanword or only a
/// part of it (`ls_type`).
enum SourceLanguageType {
  /// The source word or phrase accounts for the whole Japanese word.
  full,

  /// The source word or phrase accounts for a part of the Japanese word.
  part,
}

/// The kind of a [SenseGlossary] that is not a plain translation (`g_type`).
enum GlossaryType implements JMDictTag {
  /// Literal translation.
  lit('lit', 'literally'),

  /// Figurative translation.
  fig('fig', 'figuratively'),

  /// Explanation of the word rather than a translation.
  expl('expl', 'explanatory'),

  /// Trademark.
  tm('tm', 'trademark');

  const GlossaryType(this.code, this.description);

  @override
  final String code;

  @override
  final String description;

  static final Map<String, GlossaryType> _byCode = {
    for (final value in values) value.code: value,
  };

  /// Returns the [GlossaryType] whose [code] is [code], or `null` when this
  /// version of the package does not know the code.
  static GlossaryType? fromCode(String code) => _byCode[code];
}

/// Marker telling that a [KanjiElement] or [ReadingElement] appears in a
/// word-frequency reference (`<ke_pri>` and `<re_pri>`).
///
/// Elements carrying [news1], [ichi1], [spec1], [spec2] or [gai1] are the ones
/// marked "(P)" in the EDICT files, see [KanjiElement.isCommon].
enum ReadingPriority {
  /// Among the first 12,000 words of the "wordfreq" file compiled from the
  /// Mainichi Shimbun.
  news1,

  /// Among the second 12,000 words of the "wordfreq" file compiled from the
  /// Mainichi Shimbun.
  news2,

  /// Appears in the "Ichimango goi bunruishuu", Senmon Kyouiku Publishing,
  /// Tokyo, 1998.
  ichi1,

  /// Demoted from [ichi1] because it was observed to have a low frequency on
  /// the web and in newspapers.
  ichi2,

  /// Detected as being common, but not included in the other lists.
  spec1,

  /// Like [spec1], for somewhat less common words.
  spec2,

  /// Common loanword, based on the "wordfreq" file.
  gai1,

  /// Like [gai1], for less common loanwords.
  gai2,

  /// The element has a frequency-of-use ranking in the "wordfreq" file
  /// (`nfxx`).
  ///
  /// The ranking itself, where `1` stands for the 500 most used words, `2`
  /// for the next 500 and so on, is [KanjiElement.frequencyOfUseRanking] or
  /// [ReadingElement.frequencyOfUseRanking].
  nf;

  static final Map<String, ReadingPriority> _byCode = {
    for (final value in values) value.name: value,
  };

  /// Returns the [ReadingPriority] for a `ke_pri`/`re_pri` [code], or `null`
  /// when the code is unknown.
  ///
  /// Every `nfxx` code maps to [nf].
  static ReadingPriority? fromCode(String code) =>
      _nfPattern.hasMatch(code) ? nf : _byCode[code];

  /// Returns the ranking carried by an `nfxx` [code], or `null` for any other
  /// code.
  static int? rankingOf(String code) =>
      _nfPattern.hasMatch(code) ? int.parse(code.substring(2)) : null;

  static final RegExp _nfPattern = RegExp(r'^nf\d{2}$');
}
