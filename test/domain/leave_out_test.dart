import 'package:flutter_test/flutter_test.dart';
import 'package:pinggan_app/domain/food_search.dart';
import 'package:pinggan_app/domain/leave_out.dart';

void main() {
  SearchableFood text(String name) => SearchableFood(
    name: name,
    searchNames: name == 'Chicken breast' ? 'isi ayam' : null,
  );
  const foods = ['Tofu', 'Eggs', 'Chicken breast', 'Anchovies', 'Rice'];

  test('no search: foods left out first, then the rest, each by name', () {
    expect(
      leaveOutOrder(
        foods,
        query: '  ',
        pinned: {'Rice', 'Anchovies'}.contains,
        text: text,
      ),
      ['Anchovies', 'Rice', 'Chicken breast', 'Eggs', 'Tofu'],
    );
  });

  test('a search finds by English or Malay name, left-out or not', () {
    expect(
      leaveOutOrder(foods, query: 'ayam', pinned: (_) => false, text: text),
      ['Chicken breast'],
    );
    expect(
      leaveOutOrder(foods, query: 'egg', pinned: {'Eggs'}.contains, text: text),
      ['Eggs'],
    );
  });

  test('a search with no match is empty', () {
    expect(
      leaveOutOrder(foods, query: 'zzzz', pinned: (_) => false, text: text),
      isEmpty,
    );
  });
}
