"""Build assets/data/starter_foods.json from USDA FoodData Central.

Usage (from pinggan_app/):
    python tool/build_starter_foods.py <path to SR Legacy CSV folder>

Download the SR Legacy CSV zip (public domain) from
https://fdc.nal.usda.gov/download-datasets and unzip it; pass the folder that
holds food.csv, food_nutrient.csv and food_portion.csv.

The food list, its USDA IDs and its servings are curated by hand in
tool/starter_foods.csv, and each food's PriceCatcher item, unit weight and
edible share in tool/food_price_map.csv, and those items' names and units
(copied from DOSM's PriceCatcher item lookup) in tool/pc_items.csv. This
script only copies those
numbers; it never invents one.

Local foods USDA lacks are typed in by hand in tool/local_foods.csv, per 100 g
edible portion, from the Singapore Food Insights Database (SG FoodID, Health
Promotion Board). Its terms allow reuse, including commercial, if the app
credits SG FoodID and links its terms of use. MyFCD has no download or licence.

"As bought" foods (e.g. a whole tilapia, bone-in chicken) are weighed as
sold. Their values are their cleaned version's, scaled by its edible share,
and they are priced straight from the PriceCatcher unit.
"""

import csv
import json
import re
import sys
from fractions import Fraction
from pathlib import Path

NUTRIENTS = {
    "1008": "kcal100g",
    "1003": "protein100g",
    "1005": "carb100g",
    "1004": "fat100g",
    "2000": "sugar100g",
    "1079": "fibre100g",
    "1093": "sodiumMg100g",
}
REQUIRED = ("kcal100g", "protein100g", "carb100g", "fat100g")

# Bump when the food list or values change, so phones re-import it.
DATA_VERSION = 6

SG_FOODID_TERMS = "https://file.go.gov.sg/termsofuse-hpbsgfoodid.pdf"


def leading_amount(label: str) -> Fraction:
    """'1/4 block' -> 1/4, '23 almonds' -> 23, '1 slice' -> 1."""
    m = re.match(r"\s*(\d+/\d+|\d+(?:\.\d+)?)", label)
    return Fraction(m.group(1)) if m else Fraction(1)


def main(sr_dir: str) -> None:
    root = Path(__file__).resolve().parent.parent
    sr = Path(sr_dir)
    mapping = list(csv.DictReader(open(root / "tool" / "starter_foods.csv", encoding="utf-8")))
    local = list(csv.DictReader(open(root / "tool" / "local_foods.csv", encoding="utf-8")))
    price_map = {r["food_key"]: r for r in csv.DictReader(open(root / "tool" / "food_price_map.csv", encoding="utf-8"))}
    pc_items = {int(r["item_code"]): r for r in csv.DictReader(open(root / "tool" / "pc_items.csv", encoding="utf-8"))}
    missing = {int(r["item_code"]) for r in price_map.values()} - pc_items.keys()
    if missing:
        sys.exit(f"food_price_map.csv uses items not in pc_items.csv: {sorted(missing)}")
    unknown = price_map.keys() - {m["key"] for m in mapping} - {r["key"] for r in local}
    if unknown:
        sys.exit(f"food_price_map.csv names foods not in starter_foods.csv: {sorted(unknown)}")

    def edible_pct(key: str) -> float:
        row = price_map.get(key)
        if row is None or not row["edible_pct"]:
            if row is not None:
                sys.exit(f"{key}: mapped to PriceCatcher but no edible_pct")
            return 100.0
        return float(row["edible_pct"])

    def food_id(m: dict) -> str:
        return f"usda:{m['fdc_raw']}" + (":as-bought" if m["as_bought_of"] else "")

    ids = {r["fdc_raw"] for r in mapping} | {r["fdc_cooked"] for r in mapping if r["fdc_cooked"]}

    names = {}
    for r in csv.DictReader(open(sr / "food.csv", encoding="utf-8")):
        if r["fdc_id"] in ids:
            names[r["fdc_id"]] = r["description"]
    missing = ids - names.keys()
    if missing:
        sys.exit(f"USDA IDs not found in food.csv: {sorted(missing)}")

    values: dict[str, dict[str, float]] = {}
    for r in csv.DictReader(open(sr / "food_nutrient.csv", encoding="utf-8")):
        if r["fdc_id"] in ids and r["nutrient_id"] in NUTRIENTS:
            values.setdefault(r["fdc_id"], {})[NUTRIENTS[r["nutrient_id"]]] = float(r["amount"])

    portions: dict[str, list[dict]] = {}
    for r in csv.DictReader(open(sr / "food_portion.csv", encoding="utf-8")):
        if r["fdc_id"] in ids and r["gram_weight"]:
            portions.setdefault(r["fdc_id"], []).append(r)

    foods = []
    for m in mapping:
        raw = values.get(m["fdc_raw"], {})
        lacking = [k for k in REQUIRED if k not in raw]
        if lacking:
            sys.exit(f"{m['key']}: USDA {m['fdc_raw']} has no {lacking}")

        # Cooked weight / raw weight, from a nutrient that cooking neither adds
        # nor removes: protein for meat, fish and eggs; carbohydrate for grains
        # and pulses (they only absorb water).
        yield_factor = None
        if m["fdc_cooked"]:
            nutrient = {"protein": "protein100g", "carb": "carb100g"}[m["yield_by"]]
            cooked = values[m["fdc_cooked"]]
            yield_factor = round(raw[nutrient] / cooked[nutrient], 3)

        servings = []
        for item in filter(None, m["servings"].split(";")):
            label, prefix = item.split("=", 1)
            if prefix.replace(".", "", 1).isdigit():  # grams typed in, e.g. a 330 ml can
                servings.append({"name": label, "grams": float(prefix)})
                continue
            match = next(
                (p for p in portions.get(m["fdc_raw"], []) if p["modifier"].startswith(prefix)),
                None,
            )
            if match is None:
                sys.exit(f"{m['key']}: no USDA portion starting '{prefix}'")
            per_one = float(match["gram_weight"]) / float(match["amount"])
            servings.append({"name": label, "grams": round(per_one * float(leading_amount(label)), 1)})

        # As bought: the cleaned food's values per 100 g of what's weighed.
        scale = edible_pct(m["as_bought_of"]) / 100 if m["as_bought_of"] else 1.0
        foods.append(
            {
                "id": food_id(m),
                "source": "usda",
                "name": m["name"],
                "group": m["group"],
                "kind": m["kind"],
                **{k: round(raw[k] * scale, 3) for k in NUTRIENTS.values() if k in raw},
                "ediblePortionPct": edible_pct(m["key"]),
                "cookedYieldFactor": yield_factor,
                "servings": servings,
                "searchNames": m["search_names"],
                "usdaDescription": names[m["fdc_raw"]],
            }
        )

    # Hand-typed local foods: copied as written, blanks left out.
    for r in local:
        lacking = [k for k in REQUIRED if not r[k]]
        if lacking:
            sys.exit(f"{r['key']}: local_foods.csv has no {lacking}")
        foods.append(
            {
                "id": f"{r['source'].lower()}:{r['source_id']}",
                "source": r["source"],
                "name": r["name"],
                "group": r["group"],
                "kind": r["kind"],
                **{k: float(r[k]) for k in NUTRIENTS.values() if r[k]},
                "ediblePortionPct": float(r["edible_pct"] or 100),
                "cookedYieldFactor": None,
                "servings": [
                    {"name": label, "grams": float(grams)}
                    for label, grams in (
                        item.split("=", 1) for item in filter(None, r.get("servings", "").split(";"))
                    )
                ],
                "searchNames": r["search_names"],
            }
        )

    out = root / "assets" / "data" / "starter_foods.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    ids_by_key = {m["key"]: food_id(m) for m in mapping}
    ids_by_key.update({r["key"]: f"{r['source'].lower()}:{r['source_id']}" for r in local})
    payload = {
        "version": DATA_VERSION,
        "source": "USDA FoodData Central, SR Legacy (April 2018). Public domain. "
        "Local foods and drinks (such as Indian mackerel, durian, teh tarik and kaya): "
        "Singapore Food Insights Database (SG FoodID), Health Promotion "
        f"Board, accessed 22 Nov, 12 and 13 Dec 2026, used under {SG_FOODID_TERMS}. "
        "Edible shares of new foods priced from PriceCatcher: SG FoodID. "
        "Edible shares: USDA SR28 refuse and FAO Fisheries Technical Paper 309.",
        "foods": foods,
        # FR-COST-1: each food's PriceCatcher item and the grams in one unit.
        "priceMap": [
            {
                "foodId": ids_by_key[k],
                "itemCode": int(r["item_code"]),
                "gramsPerUnit": float(r["grams_per_unit"]),
                "confidence": float(r["confidence"]),
            }
            for k, r in price_map.items()
        ],
        # The items' names and units, as in DOSM's PriceCatcher item lookup.
        "pcItems": [
            {
                "itemCode": code,
                "item": r["item"],
                "unit": r["unit"],
                "itemGroup": r["item_group"],
                "itemCategory": r["item_category"],
            }
            for code, r in sorted(pc_items.items())
        ],
    }
    out.write_text(json.dumps(payload, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Wrote {len(foods)} foods, {len(price_map)} priced from PriceCatcher, to {out.relative_to(root)}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
