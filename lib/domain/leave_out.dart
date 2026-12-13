import 'food_search.dart';

/// The order of the Leave Out list on Plan My Week.
///
/// With no [query], foods already left out ([pinned]) come first, then the
/// rest, each by name. [pinned] is the set from when the list opened, so a
/// food doesn't jump away when it's ticked. With a [query], it's the same
/// smart search as Log Food (words in any order, Malay names, typos).
List<T> leaveOutOrder<T>(
  Iterable<T> foods, {
  required String query,
  required bool Function(T) pinned,
  required SearchableFood Function(T) text,
}) {
  if (query.trim().isEmpty) {
    int byName(T a, T b) =>
        text(a).name.toLowerCase().compareTo(text(b).name.toLowerCase());
    return [
      ...foods.where(pinned).toList()..sort(byName),
      ...foods.where((f) => !pinned(f)).toList()..sort(byName),
    ];
  }
  return rankFoods(foods, query, text: text).items;
}
