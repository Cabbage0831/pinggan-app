/// Short food names for lists and titles.
library;

/// A food's name without its descriptions, for lists and titles:
///
/// - the part before the first comma: "Chicken breast, bone-in (as
///   bought)" → "Chicken breast";
/// - without a bracket that lists more than one thing: "Chicken breast
///   fillet (boneless, skinless)" → "Chicken breast fillet". Cutting at
///   that bracket's comma instead used to leave "(boneless" (BUG-033).
///
/// A bracket with no comma is usually another name for the food and
/// stays: "Seaweed (nori)", "Lentils (dhal)".
String shortFoodName(String name) {
  var depth = 0;
  var open = -1;
  for (var i = 0; i < name.length; i++) {
    switch (name[i]) {
      case '(':
        if (depth == 0) open = i;
        depth++;
      case ')':
        if (depth > 0) depth--;
      case ',' when depth == 0:
        return name.substring(0, i).trim();
      case ',':
        return name.substring(0, open).trim();
    }
  }
  return name.trim();
}
