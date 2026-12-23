import '../data/database.dart';
import '../data/queries.dart';
import 'progress.dart';

/// A favourite shop's price is used only while it is this fresh (FR-COST-3).
const premiseMaxAgeDays = 7;

/// How old the newest downloaded price may be before the app warns that costs
/// may be off. DOSM is usually a day behind, and the nightly job fails past
/// the same 7 days, so older data means the job, DOSM or the download stopped.
const priceDataMaxAgeDays = 7;

/// Days since [newest], the newest price date on the phone, when that is more
/// than [priceDataMaxAgeDays] before [today]; null while prices are recent.
int? oldPriceDataDays({required String newest, required String today}) {
  final age = daysBetween(newest, today);
  return age > priceDataMaxAgeDays ? age : null;
}

/// How many shops near the favourite one are tried, nearest first, for an
/// item the favourite shop doesn't sell (item 13).
const nearbyShopCount = 25;

/// Shops further than this from the favourite one aren't tried: a price
/// from a shop you won't drive to is worse than your district's median
/// (Law, 18 Dec 2026: 15 km).
const nearbyShopMaxKm = 15.0;

/// DOSM item groups whose per-kg items are weighed out at the till: fresh
/// food (BARANGAN SEGAR: meat, fish, vegetables, fruit) and dry goods
/// (BARANGAN KERING: onions, beans, peanuts). Per-kg items in other groups
/// come in a sealed 1 kg pack, like BARANGAN BERBUNGKUS (sugar, packet
/// cooking oil, glutinous rice) and MINUMAN (Quaker Oats).
const weighedOutGroups = {'BARANGAN SEGAR', 'BARANGAN KERING'};

/// Whether a PriceCatcher item in DOSM's [itemGroup] is sold as a sealed
/// pack rather than weighed out. A missing or blank group counts as
/// weighed out, as every per-kg item did before.
bool soldInPack(String? itemGroup) {
  final group = itemGroup?.trim() ?? '';
  return group.isNotEmpty && !weighedOutGroups.contains(group);
}

/// A PriceCatcher shop near the favourite one, [km] from it.
typedef NearbyShop = ({int code, String name, double km});

/// National medians are stored under this area key.
const nationalAreaKey = 'MY';

/// The price that costs a food, and where it came from (FR-COST-3, 4).
class PriceQuote {
  const PriceQuote({
    required this.level,
    required this.rm,
    required this.unitGrams,
    required this.unitLabel,
    required this.date,
    this.area,
    this.ediblePct = 100,
    this.packed = false,
  });

  final PriceLevel level;

  /// RM for one [unitGrams] unit, e.g. RM 14.19 for 30 eggs (1,875 g).
  final double rm;
  final double unitGrams;

  /// The unit as shown: "kg", "30 eggs", "425 g".
  final String unitLabel;

  /// 'YYYY-MM-DD': the newest price behind a median, or when the user set
  /// their price.
  final String date;

  /// District, state or shop name, for medians and shop prices.
  final String? area;

  /// The share of the bought weight that is eaten. A PriceCatcher unit is
  /// sold with bones, shells or peel; the user's own price is per gram
  /// logged, so it stays 100.
  final double ediblePct;

  /// A PriceCatcher item sold as a sealed pack ([soldInPack]), even when
  /// it's priced per kg.
  final bool packed;

  /// Cost of [rawGrams] eaten (FR-COST-2): grams bought ÷ grams per unit ×
  /// unit price, where grams bought = grams eaten ÷ edible share.
  double costFor(double rawGrams) =>
      rawGrams * 100 / ediblePct / unitGrams * rm;

  /// RM per 100 g eaten, for comparing foods.
  double get per100g => costFor(100);
}

/// What resolves prices: everything [PriceBook.quoteFor] needs, read from
/// the database in one go so a list of foods can be priced without a query
/// each (see `loadPriceBook`).
class PriceBook {
  PriceBook({
    required this.today,
    this.state,
    this.district,
    this.premiseCode,
    this.premiseName,
    this.nearbyShops = const [],
    this.overrides = const {},
    this.maps = const {},
    this.snapshots = const {},
    this.units = const {},
    this.groups = const {},
  });

  /// An empty book: no prices at all.
  factory PriceBook.empty(DateTime today) => PriceBook(today: today);

  final DateTime today;
  final String? state;
  final String? district;
  final int? premiseCode;
  final String? premiseName;

  /// PriceCatcher shops within [nearbyShopMaxKm] of the favourite shop,
  /// nearest first, not counting it (item 13).
  final List<NearbyShop> nearbyShops;

  /// The user's standing prices, by food ID (FR-COST-8).
  final Map<String, PriceOverride> overrides;

  /// Each food's PriceCatcher item, by food ID (FR-COST-1).
  final Map<String, FoodPriceMap> maps;

  /// Medians by (item code, level, area key).
  final Map<(int, SnapshotLevel, String), PriceSnapshot> snapshots;

  /// DOSM's unit per item code, e.g. "1kg", "30 biji".
  final Map<int, String> units;

  /// DOSM's item group per item code, e.g. "BARANGAN SEGAR".
  final Map<int, String> groups;

  bool get hasMedians => snapshots.isNotEmpty;

  /// The first price that exists, in FR-COST-3 order, or null when the user
  /// must be asked (FR-COST-7): the user's own price, their shop's, the
  /// nearest shop's that has it (item 13), then district, state and
  /// national medians.
  PriceQuote? quoteFor(Food food) {
    final own = overrides[food.id];
    if (own != null) {
      return PriceQuote(
        level: PriceLevel.personal,
        rm: own.priceRm,
        unitGrams: own.unitGrams,
        unitLabel: gramsLabel(own.unitGrams),
        date: isoDay(own.updatedAt),
      );
    }
    final map = maps[food.id];
    if (map == null) return null;

    PriceQuote? from(
      SnapshotLevel level,
      String? key,
      String? area, {
      bool nearby = false,
    }) {
      if (key == null) return null;
      final s = snapshots[(map.itemCode, level, key)];
      if (s == null) return null;
      return PriceQuote(
        level: switch (level) {
          SnapshotLevel.premise when nearby => PriceLevel.nearbyShop,
          SnapshotLevel.premise => PriceLevel.premise,
          SnapshotLevel.district => PriceLevel.district,
          SnapshotLevel.state => PriceLevel.state,
          SnapshotLevel.national => PriceLevel.national,
        },
        rm: s.medianRm,
        unitGrams: map.gramsPerUnit,
        unitLabel: unitLabel(units[map.itemCode], map.gramsPerUnit),
        date: s.asOfDate,
        area: area,
        ediblePct: food.ediblePortionPct,
        packed: soldInPack(groups[map.itemCode]),
      );
    }

    final shop = from(
      SnapshotLevel.premise,
      premiseCode?.toString(),
      premiseName,
    );
    if (shop != null && _ageDays(shop.date) < premiseMaxAgeDays) return shop;
    // Not sold there (or not lately): the nearest shop that sells it.
    for (final near in nearbyShops) {
      final q = from(
        SnapshotLevel.premise,
        '${near.code}',
        near.name,
        nearby: true,
      );
      if (q != null && _ageDays(q.date) < premiseMaxAgeDays) return q;
    }
    return from(SnapshotLevel.district, district, district) ??
        from(SnapshotLevel.state, state, state) ??
        from(SnapshotLevel.national, nationalAreaKey, null);
  }

  /// Whole calendar days since [isoDate], counted in UTC so a daylight
  /// saving change can't make a day 23 hours long.
  int _ageDays(String isoDate) {
    final then = DateTime.parse(isoDate);
    return DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(then.year, then.month, then.day)).inDays;
  }
}

/// DOSM's unit as shown to the user: "1kg" → "kg", "30 biji" → "30 eggs",
/// "227g" → "227 g". Falls back to the unit's weight.
String unitLabel(String? dosmUnit, double gramsPerUnit) {
  final m = RegExp(
    r'^(\d+(?:\.\d+)?)\s*(kg|g|biji|ml|l)$',
    caseSensitive: false,
  ).firstMatch(dosmUnit?.trim() ?? '');
  if (m == null) return gramsLabel(gramsPerUnit);
  final n = m.group(1)!;
  final unit = m.group(2)!.toLowerCase();
  if (n == '1' && unit != 'biji') return unit;
  return '$n ${unit == 'biji' ? 'eggs' : unit}';
}

/// 1000 → "kg", 500 → "500 g".
String gramsLabel(double g) => g == 1000
    ? 'kg'
    : '${g == g.roundToDouble() ? g.round() : g.toStringAsFixed(1)} g';

/// Splits a meal's price across its items by their share of its calories
/// (FR-COST-14), in whole sen that add up to the price exactly. Items with
/// no calories share equally when the whole meal has none.
List<double> splitByCalories(double priceRm, List<double> kcals) {
  if (kcals.isEmpty) return const [];
  final total = kcals.fold(0.0, (a, b) => a + b);
  final weights = total > 0 ? kcals : List.filled(kcals.length, 1.0);
  final sum = total > 0 ? total : kcals.length.toDouble();
  final sen = (priceRm * 100).round();
  final exact = [for (final w in weights) sen * w / sum];
  final shares = [for (final x in exact) x.floor()];
  // Hand the sen lost to rounding down to the largest remainders.
  var left = sen - shares.fold(0, (a, b) => a + b);
  final order = List.generate(kcals.length, (i) => i)
    ..sort((a, b) => (exact[b] - shares[b]).compareTo(exact[a] - shares[a]));
  for (final i in order) {
    if (left == 0) break;
    shares[i]++;
    left--;
  }
  return [for (final s in shares) s / 100];
}

/// Food spend over some entries (FR-COST-10).
class Spend {
  const Spend({
    required this.rm,
    required this.pricedProteinG,
    required this.unpriced,
  });

  /// Total RM: priced entries, plus prices paid for meals eaten out.
  final double rm;

  /// Protein from the entries counted in [rm].
  final double pricedProteinG;

  /// Entries with no price, left out of [rm].
  final int unpriced;

  /// RM per 10 g of protein, or null with no priced protein.
  double? get per10gProtein =>
      pricedProteinG > 0 ? rm / pricedProteinG * 10 : null;

  /// Grams of protein per ringgit (higher is better), or null when nothing
  /// was paid for.
  double? get proteinPerRm =>
      rm > 0 && pricedProteinG > 0 ? pricedProteinG / rm : null;
}

/// Spend for [entries] and the [payments] made for meals among them. An
/// entry covered by a payment counts through the payment, so the total is
/// exactly what was paid even before its items are logged.
Spend spendOf(Iterable<MealEntry> entries, Iterable<MealPayment> payments) {
  final paid = {for (final p in payments) p.id};
  var rm = payments.fold(0.0, (a, p) => a + p.priceRm);
  var protein = 0.0;
  var unpriced = 0;
  for (final e in entries) {
    if (e.mealPaymentId != null && paid.contains(e.mealPaymentId)) {
      protein += e.proteinG;
    } else if (e.costRm != null) {
      rm += e.costRm!;
      protein += e.proteinG;
    } else {
      unpriced++;
    }
  }
  return Spend(rm: rm, pricedProteinG: protein, unpriced: unpriced);
}

/// The first of [slots] with a logged food that has no price and isn't
/// covered by a price paid (counted the same way as [spendOf]), or null
/// when everything is priced.
MealSlot? firstUnpricedSlot(
  Iterable<MealSlot> slots,
  Iterable<MealEntry> entries,
  Iterable<MealPayment> payments,
) {
  final paid = {for (final p in payments) p.id};
  bool unpriced(MealEntry e) =>
      e.costRm == null &&
      !(e.mealPaymentId != null && paid.contains(e.mealPaymentId));
  return slots
      .where((s) => entries.any((e) => e.slot == s && unpriced(e)))
      .firstOrNull;
}
