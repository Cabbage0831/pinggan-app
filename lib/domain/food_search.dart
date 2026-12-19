/// Ranked, forgiving food search (item 15), modelled on HargaSmart's item
/// search: words in any order, plurals, small typos, English and Malay
/// words for the same food, tiered ranking, stopwords and a closest-match
/// fallback when nothing matches every word.
///
/// Pure Dart with no database, so it is easy to test. The data layer loads
/// the foods and calls [rankFoods].
library;

/// English (or common) word or phrase -> Malay words for it. Keys are
/// singular and lower-case; the first value is the usual word. The map is
/// read both ways, so a Malay search also finds a food with an English name.
const foodSynonyms = <String, List<String>>{
  // Poultry, meat and eggs
  'chicken': ['ayam'],
  'breast': ['dada'],
  'fillet': ['isi'],
  'thigh': ['peha', 'paha'],
  'drumstick': ['paha'],
  'wing': ['kepak'],
  'feet': ['kaki'],
  'liver': ['hati'],
  'gizzard': ['hempedal'],
  'meat': ['daging'],
  'beef': ['daging lembu', 'lembu'],
  'mutton': ['kambing'],
  'lamb': ['kambing'],
  'goat': ['kambing'],
  'pork': ['babi'],
  'buffalo': ['kerbau'],
  'minced': ['cincang'],
  'mince': ['cincang'],
  'ground': ['cincang'],
  'sausage': ['sosej'],
  'egg': ['telur'],
  'duck egg': ['telur itik'],
  'quail egg': ['telur puyuh'],
  'salted egg': ['telur masin'],
  'egg white': ['putih telur'],
  'egg yolk': ['kuning telur'],
  // Seafood
  'fish': ['ikan'],
  'anchovy': ['bilis', 'ikan bilis'],
  'mackerel': ['kembung'],
  'sardine': ['sardin'],
  'squid': ['sotong'],
  'cuttlefish': ['sotong'],
  'prawn': ['udang'],
  'shrimp': ['udang'],
  'crab': ['ketam'],
  'cockle': ['kerang'],
  'clam': ['kerang'],
  'oyster': ['tiram'],
  'pomfret': ['bawal'],
  // Staples
  'rice': ['nasi', 'beras'],
  'glutinous rice': ['pulut'],
  'porridge': ['bubur'],
  'congee': ['bubur'],
  'flour': ['tepung'],
  'noodle': ['mee', 'mi'],
  'vermicelli': ['bihun'],
  'flat noodle': ['kuetiau', 'kuey teow'],
  'bread': ['roti'],
  'biscuit': ['biskut'],
  'cracker': ['biskut'],
  'oat': ['oat'],
  'cereal': ['bijirin'],
  'potato': ['kentang', 'ubi kentang'],
  'sweet potato': ['keledek', 'ubi keledek'],
  'tapioca': ['ubi kayu'],
  'cassava': ['ubi kayu'],
  'corn': ['jagung'],
  // Oils, fats, dairy, sugar
  'oil': ['minyak'],
  'ghee': ['minyak sapi'],
  'butter': ['mentega'],
  'margarine': ['marjerin'],
  'cheese': ['keju'],
  'cream': ['krim'],
  'ice cream': ['aiskrim'],
  'yogurt': ['yoghurt', 'dadih'],
  'yoghurt': ['yogurt', 'dadih'],
  'milk': ['susu'],
  'milk powder': ['susu tepung'],
  'condensed milk': ['susu pekat'],
  'evaporated milk': ['susu sejat'],
  'sugar': ['gula'],
  'brown sugar': ['gula perang'],
  'salt': ['garam'],
  'honey': ['madu'],
  'jam': ['jem'],
  'coconut': ['kelapa'],
  'coconut milk': ['santan'],
  // Vegetables and herbs
  'vegetable': ['sayur'],
  'onion': ['bawang'],
  'spring onion': ['daun bawang'],
  'garlic': ['bawang putih'],
  'ginger': ['halia'],
  'lemongrass': ['serai'],
  'coriander': ['ketumbar'],
  'chili': ['cili', 'lada'],
  'chilli': ['cili', 'lada'],
  'capsicum': ['lada benggala'],
  'bell pepper': ['lada benggala'],
  'tomato': ['tomato'],
  'cabbage': ['kubis'],
  'carrot': ['lobak merah'],
  'radish': ['lobak'],
  'cucumber': ['timun'],
  'eggplant': ['terung'],
  'brinjal': ['terung'],
  'spinach': ['bayam'],
  'water spinach': ['kangkung'],
  'mustard green': ['sawi'],
  'long bean': ['kacang panjang'],
  'okra': ['bendi'],
  'lady finger': ['bendi'],
  'bean sprout': ['taugeh', 'tauge'],
  'bitter gourd': ['peria'],
  'pumpkin': ['labu'],
  'mushroom': ['cendawan'],
  'seaweed': ['rumpai laut'],
  'bamboo shoot': ['rebung'],
  'celery': ['saderi'],
  'broccoli': ['brokoli'],
  // Fruit
  'fruit': ['buah'],
  'banana': ['pisang'],
  'apple': ['epal'],
  'orange': ['oren', 'limau'],
  'grape': ['anggur'],
  'papaya': ['betik'],
  'pineapple': ['nanas', 'nenas'],
  'watermelon': ['tembikai'],
  'guava': ['jambu'],
  'lime': ['limau nipis', 'limau'],
  'lemon': ['limau'],
  'mango': ['mangga'],
  'starfruit': ['belimbing'],
  'mangosteen': ['manggis'],
  'raisin': ['kismis'],
  // Beans, nuts, soy
  'peanut': ['kacang tanah'],
  'nut': ['kacang'],
  'bean': ['kacang'],
  'soybean': ['kacang soya'],
  'soy': ['soya'],
  'tofu': ['tauhu'],
  'bean curd': ['tauhu'],
  'tempeh': ['tempe'],
  'cashew': ['gajus'],
  'almond': ['badam'],
  'sesame': ['bijan'],
  // Sauces and drinks
  'sauce': ['sos'],
  'soy sauce': ['kicap'],
  'oyster sauce': ['sos tiram'],
  'chilli sauce': ['sos cili'],
  'chili sauce': ['sos cili'],
  'ketchup': ['sos tomato'],
  'tomato sauce': ['sos tomato'],
  'vinegar': ['cuka'],
  'coffee': ['kopi'],
  'tea': ['teh'],
  'milk tea': ['teh tarik', 'teh susu'],
  'water': ['air'],
  'juice': ['jus'],
  'drink': ['minuman', 'air'],
  'chocolate': ['coklat'],
  'ice': ['ais'],
  // Cooking
  'fried': ['goreng'],
  'boiled': ['rebus'],
  'dried': ['kering'],
  'salted': ['masin'],
  'sweet': ['manis'],
  'steamed': ['kukus'],
  'grilled': ['bakar'],
};

const _stopwords = {
  'a', 'an', 'the', 'of', 'and', 'or', 'with', 'for', 'in', //
  'dan', 'atau', 'yang', 'dengan',
};

const _tierExact = 0.90;
const _tierPrefix = 0.70;
const _tierWord = 0.50;
const _fuzzyMinRatio = 0.80;
const _fuzzyMinLength = 4;
const _altPenalty = 0.01;

/// The searchable text of one food. Search names are comma-separated.
class SearchableFood {
  const SearchableFood({required this.name, this.brand, this.searchNames});
  final String name;
  final String? brand;
  final String? searchNames;
}

/// A food that matched, with its score (0 to 1).
class FoodMatch<T> {
  const FoodMatch(this.item, this.score);
  final T item;
  final double score;
}

/// What a search found. [closest] is true when no food matched every word,
/// so [matches] are the foods that matched the most words instead.
class FoodSearchResult<T> {
  const FoodSearchResult(this.matches, {this.closest = false});
  final List<FoodMatch<T>> matches;
  final bool closest;
  List<T> get items => [for (final m in matches) m.item];
}

final _wordRe = RegExp(r'[a-z0-9%_]+');

List<String> _words(String text) => [
  for (final m in _wordRe.allMatches(text.toLowerCase())) m.group(0)!,
];

/// Both directions of [foodSynonyms]: each Malay word also leads back to its
/// English words.
final Map<String, List<String>> _synonyms = () {
  final map = <String, List<String>>{};
  void add(String key, String value) {
    final list = map.putIfAbsent(key, () => []);
    if (value != key && !list.contains(value)) list.add(value);
  }

  foodSynonyms.forEach((english, malay) {
    for (final m in malay) {
      add(english, m);
    }
  });
  foodSynonyms.forEach((english, malay) {
    for (final m in malay) {
      add(m, english);
    }
  });
  return map;
}();

final int _maxPhraseWords = _synonyms.keys
    .map((k) => k.split(' ').length)
    .reduce((a, b) => a > b ? a : b);

final List<String> _singleWordKeys = [
  for (final k in _synonyms.keys)
    if (!k.contains(' ')) k,
];

/// The singular of an English plural, e.g. noodles -> noodle,
/// anchovies -> anchovy. Words that aren't plurals come back unchanged.
String singular(String word) {
  if (word.length <= 3 || word.endsWith('ss') || word.endsWith('us')) {
    return word;
  }
  if (word.endsWith('ies')) return '${word.substring(0, word.length - 3)}y';
  if (word.endsWith('ves')) return '${word.substring(0, word.length - 3)}f';
  if (word.endsWith('oes') ||
      word.endsWith('ches') ||
      word.endsWith('shes') ||
      word.endsWith('xes') ||
      word.endsWith('sses')) {
    return word.substring(0, word.length - 2);
  }
  if (word.endsWith('s')) return word.substring(0, word.length - 1);
  return word;
}

/// How alike two words are, 0 to 1 (1 - edit distance / longer length).
double similarity(String a, String b) {
  if (a == b) return 1;
  if (a.isEmpty || b.isEmpty) return 0;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      cur[j] = [
        prev[j] + 1,
        cur[j - 1] + 1,
        prev[j - 1] + cost,
      ].reduce((x, y) => x < y ? x : y);
    }
    prev = cur;
  }
  final longer = a.length > b.length ? a.length : b.length;
  return 1 - prev[b.length] / longer;
}

/// Turns a search into concepts. Each concept is a list of alternative
/// words or phrases (the typed word first, then its other-language words);
/// a food must match every concept.
List<List<String>> expandQuery(String query) {
  var tokens = [
    for (final w in _words(query))
      if (!_stopwords.contains(w)) w,
  ];
  // A search made only of stopwords still searches for them.
  if (tokens.isEmpty) tokens = _words(query);

  final concepts = <List<String>>[];
  var i = 0;
  while (i < tokens.length) {
    var matched = false;
    final most = _maxPhraseWords < tokens.length - i
        ? _maxPhraseWords
        : tokens.length - i;
    for (var n = most; n >= 1; n--) {
      final raw = tokens.sublist(i, i + n).join(' ');
      final one = tokens.sublist(i, i + n).map(singular).join(' ');
      final key = _synonyms.containsKey(raw)
          ? raw
          : _synonyms.containsKey(one)
          ? one
          : null;
      if (key == null) continue;
      concepts.add({raw, key, ..._synonyms[key]!}.toList());
      i += n;
      matched = true;
      break;
    }
    if (matched) continue;
    final token = tokens[i];
    final alts = {token, singular(token)};
    // A misspelt word that is close to a known one, e.g. chiken -> chicken.
    if (token.length >= 5) {
      String? best;
      var bestRatio = 0.82;
      for (final k in _singleWordKeys) {
        final r = similarity(token, k);
        if (r >= bestRatio) {
          bestRatio = r;
          best = k;
        }
      }
      if (best != null) alts.addAll([best, ..._synonyms[best]!]);
    }
    concepts.add(alts.toList());
    i++;
  }
  return concepts;
}

class _Field {
  _Field(String text, this.weight)
    : words = _words(text),
      singularWords = _words(text).map(singular).toList() {
    joined = words.join(' ');
    singularJoined = singularWords.join(' ');
    raw = text.toLowerCase();
  }
  final double weight;
  final List<String> words;
  final List<String> singularWords;
  late final String joined;
  late final String singularJoined;
  late final String raw;
}

List<_Field> _fields(SearchableFood f) => [
  _Field(f.name, 1.0),
  for (final n in (f.searchNames ?? '').split(','))
    if (n.trim().isNotEmpty) _Field(n, 0.9),
  if (f.brand != null && f.brand!.trim().isNotEmpty) _Field(f.brand!, 0.7),
];

double _fieldScore(String alt, _Field f) {
  if (f.joined.isEmpty) return 0;
  final altOne = _words(alt).map(singular).join(' ');
  final w = f.weight;
  if (f.joined == alt || f.singularJoined == altOne) {
    return _tierExact + 0.1 * w;
  }
  if (f.joined.startsWith(alt) || f.singularJoined.startsWith(altOne)) {
    return _tierPrefix + 0.1 * w;
  }
  final padded = ' ${f.singularJoined} ';
  if (padded.contains(' $altOne ')) return _tierWord + 0.1 * w;
  if (altOne.length >= 3 && padded.contains(' $altOne')) {
    return _tierWord + 0.05 * w;
  }
  // Anywhere inside a word (e.g. "85%"), only for longer searches.
  if ((alt.length >= 4 || alt.contains(RegExp('[%_]'))) &&
      f.raw.contains(alt)) {
    return 0.3 + 0.05 * w;
  }
  // A typo within the field's words.
  final n = altOne.split(' ').length;
  if (altOne.length >= _fuzzyMinLength && f.singularWords.length >= n) {
    var best = 0.0;
    for (var j = 0; j + n <= f.singularWords.length; j++) {
      final window = f.singularWords.sublist(j, j + n).join(' ');
      if ((window.length - altOne.length).abs() > 2) continue;
      final r = similarity(altOne, window);
      if (r > best) best = r;
    }
    if (best >= _fuzzyMinRatio) return 0.2 * best + 0.15 * best * w;
  }
  return 0;
}

double _conceptScore(List<String> alts, List<_Field> fields) {
  var best = 0.0;
  for (var i = 0; i < alts.length; i++) {
    for (final f in fields) {
      var s = _fieldScore(alts[i], f);
      if (s > 0) {
        s -= _altPenalty * i;
        if (s > best) best = s;
      }
    }
  }
  return best;
}

/// Ranks [items] against [query], best first. [own] marks the user's own
/// foods, which always come before bundled ones. Ties are by name.
/// Whether an item matches every word of [query], as a full (not closest)
/// match of [rankFoods] would. The query is expanded once, so a long list
/// can be filtered without expanding it per item.
bool Function(T) fullMatcher<T>(
  String query, {
  required SearchableFood Function(T) text,
}) {
  final concepts = expandQuery(query);
  return (item) {
    if (concepts.isEmpty) return false;
    final fields = _fields(text(item));
    return concepts.every((c) => _conceptScore(c, fields) > 0);
  };
}

FoodSearchResult<T> rankFoods<T>(
  Iterable<T> items,
  String query, {
  required SearchableFood Function(T) text,
  bool Function(T)? own,
  int? limit,
}) {
  final concepts = expandQuery(query);
  if (concepts.isEmpty) return const FoodSearchResult([]);

  final rows = [
    for (final item in items)
      (item: item, food: text(item), fields: _fields(text(item))),
  ];
  final scores = [
    for (final r in rows)
      [for (final c in concepts) _conceptScore(c, r.fields)],
  ];

  // Words that match no food at all are dropped, so one bad word doesn't
  // hide everything; the result is then only the closest match.
  final tracked = [
    for (var c = 0; c < concepts.length; c++)
      if (scores.any((s) => s[c] > 0)) c,
  ];
  if (tracked.isEmpty) return const FoodSearchResult([]);
  var closest = tracked.length < concepts.length;

  var found = <(int, double)>[];
  for (var r = 0; r < rows.length; r++) {
    final s = scores[r];
    if (tracked.every((c) => s[c] > 0)) {
      found.add((
        r,
        tracked.map((c) => s[c]).reduce((a, b) => a + b) / tracked.length,
      ));
    }
  }
  if (found.isEmpty) {
    closest = true;
    for (var r = 0; r < rows.length; r++) {
      final hit = [
        for (final c in tracked)
          if (scores[r][c] > 0) scores[r][c],
      ];
      if (hit.isNotEmpty) {
        found.add((r, hit.reduce((a, b) => a + b) / tracked.length));
      }
    }
  }

  bool isOwn(int r) => own?.call(rows[r].item) ?? false;
  found.sort((a, b) {
    final o = (isOwn(b.$1) ? 1 : 0) - (isOwn(a.$1) ? 1 : 0);
    if (o != 0) return o;
    final s = b.$2.compareTo(a.$2);
    if (s != 0) return s;
    return rows[a.$1].food.name.toLowerCase().compareTo(
      rows[b.$1].food.name.toLowerCase(),
    );
  });
  if (limit != null && found.length > limit) found = found.sublist(0, limit);
  return FoodSearchResult([
    for (final (r, s) in found) FoodMatch(rows[r].item, s > 1 ? 1 : s),
  ], closest: closest);
}
