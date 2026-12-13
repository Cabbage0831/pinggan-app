/// Reads a value nested inside decoded JSON, for example
/// `jsonAt(body, ['contents', 0, 'parts'])`.
///
/// Each step is cast to a `Map` (for a `String` key) or a `List` (for an
/// `int` index), so a request with the wrong shape fails the test with a
/// clear cast error instead of a call on `dynamic`.
Object? jsonAt(Object? json, List<Object> path) {
  var node = json;
  for (final step in path) {
    node = switch (step) {
      final String key => (node! as Map<String, dynamic>)[key],
      final int index => (node! as List<dynamic>)[index],
      _ => throw ArgumentError.value(step, 'path', 'use String or int steps'),
    };
  }
  return node;
}
