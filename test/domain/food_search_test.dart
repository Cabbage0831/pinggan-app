import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/food_search.dart';

void main() {
  const foods = [
    SearchableFood(
      name: 'Chicken breast fillet (boneless, skinless)',
      searchNames: 'chicken fillet, isi ayam, dada ayam, ayam',
    ),
    SearchableFood(name: 'Chicken wings', searchNames: 'kepak ayam, ayam'),
    SearchableFood(name: 'Rice vermicelli', searchNames: 'bihun, mee hoon'),
    SearchableFood(name: 'Instant noodles', searchNames: 'mi segera, maggi'),
    SearchableFood(name: 'Anchovies, dried', searchNames: 'ikan bilis, bilis'),
    SearchableFood(name: 'Broccoli', searchNames: 'brokoli'),
    SearchableFood(name: 'Teh tarik', searchNames: 'teh tarik, milk tea, teh'),
    SearchableFood(name: 'Nasi goreng'),
    SearchableFood(
      name: 'Minced beef (85% lean)',
      searchNames: 'daging cincang',
    ),
  ];

  List<String> search(String q, {bool Function(SearchableFood)? own}) =>
      rankFoods(
        foods,
        q,
        text: (f) => f,
        own: own,
      ).items.map((f) => f.name).toList();

  test('words in any order', () {
    expect(search('fillet chicken').first, startsWith('Chicken breast fillet'));
    expect(search('ayam isi').first, startsWith('Chicken breast fillet'));
  });

  test('plurals and singulars find the same food', () {
    expect(search('anchovy'), ['Anchovies, dried']);
    expect(search('noodle'), contains('Instant noodles'));
    expect(search('chicken wing'), ['Chicken wings']);
  });

  test('small typos still match', () {
    expect(search('chiken wings'), ['Chicken wings']);
    expect(search('brocoli'), ['Broccoli']);
    // Short words aren't guessed at.
    expect(search('tex'), isEmpty);
  });

  test('English finds Malay names and Malay finds English names', () {
    expect(search('fried rice'), ['Nasi goreng']);
    expect(search('ayam'), hasLength(2));
    expect(search('kepak'), ['Chicken wings']);
    expect(search('milk tea'), ['Teh tarik']);
  });

  test('ranks a whole-name match above a word inside a name', () {
    final r = search('chicken');
    expect(r, hasLength(2));
    // Both start with "chicken"; ties go by name.
    expect(r.first, startsWith('Chicken breast'));
    expect(search('bihun').first, 'Rice vermicelli');
  });

  test('the user\'s own foods come first', () {
    final r = search('chicken', own: (f) => f.name == 'Chicken wings');
    expect(r.first, 'Chicken wings');
  });

  test('stopwords are ignored', () {
    expect(search('the chicken with wings'), ['Chicken wings']);
    expect(search('ikan dan bilis'), ['Anchovies, dried']);
  });

  test('a word that matches nothing gives the closest foods', () {
    final r = rankFoods(foods, 'chicken zzzz', text: (f) => f);
    expect(r.closest, isTrue);
    expect(r.items, hasLength(2));
    final exact = rankFoods(foods, 'chicken wings', text: (f) => f);
    expect(exact.closest, isFalse);
  });

  test('one matcher per search agrees with ranking each food alone', () {
    for (final q in [
      'ayam',
      'chicken zzzz',
      'fillet chicken',
      'noodle',
      'teh',
      'ikan bilis',
      '85%',
      'zzzz',
      '',
    ]) {
      final matches = fullMatcher<SearchableFood>(q, text: (f) => f);
      for (final f in foods) {
        final alone = rankFoods([f], q, text: (x) => x);
        expect(
          matches(f),
          alone.matches.isNotEmpty && !alone.closest,
          reason: '"$q" on ${f.name}',
        );
      }
    }
  });

  test('% is a plain character', () {
    expect(search('85%'), ['Minced beef (85% lean)']);
    expect(search('%'), ['Minced beef (85% lean)']);
  });

  test('singular', () {
    expect(singular('anchovies'), 'anchovy');
    expect(singular('noodles'), 'noodle');
    expect(singular('tomatoes'), 'tomato');
    expect(singular('glass'), 'glass');
    expect(singular('asparagus'), 'asparagus');
  });
}
