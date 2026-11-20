"""Build assets/data/starter_foods.json from USDA FoodData Central.

Usage (from pinggan_app/):
    python tool/build_starter_foods.py <path to SR Legacy CSV folder>

Download the SR Legacy CSV zip (public domain) from
https://fdc.nal.usda.gov/download-datasets and unzip it; pass the folder that
holds food.csv, food_nutrient.csv and food_portion.csv.

The food list, its USDA IDs and its servings are curated by hand in
tool/starter_foods.csv. This script only copies USDA's numbers; it never
invents one. Malaysian dishes and local fish come from MyFCD separately.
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
DATA_VERSION = 1


def leading_amount(label: str) -> Fraction:
    """'1/4 block' -> 1/4, '23 almonds' -> 23, '1 slice' -> 1."""
    m = re.match(r"\s*(\d+/\d+|\d+(?:\.\d+)?)", label)
    return Fraction(m.group(1)) if m else Fraction(1)


def main(sr_dir: str) -> None:
    root = Path(__file__).resolve().parent.parent
    sr = Path(sr_dir)
    mapping = list(csv.DictReader(open(root / "tool" / "starter_foods.csv", encoding="utf-8")))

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
            match = next(
                (p for p in portions.get(m["fdc_raw"], []) if p["modifier"].startswith(prefix)),
                None,
            )
            if match is None:
                sys.exit(f"{m['key']}: no USDA portion starting '{prefix}'")
            per_one = float(match["gram_weight"]) / float(match["amount"])
            servings.append({"name": label, "grams": round(per_one * float(leading_amount(label)), 1)})

        foods.append(
            {
                "id": f"usda:{m['fdc_raw']}",
                "source": "usda",
                "name": m["name"],
                "group": m["group"],
                "kind": m["kind"],
                **{k: raw[k] for k in NUTRIENTS.values() if k in raw},
                "cookedYieldFactor": yield_factor,
                "servings": servings,
                "usdaDescription": names[m["fdc_raw"]],
            }
        )

    out = root / "assets" / "data" / "starter_foods.json"
    out.parent.mkdir(parents=True, exist_ok=True)
    payload = {
        "version": DATA_VERSION,
        "source": "USDA FoodData Central, SR Legacy (April 2018). Public domain.",
        "foods": foods,
    }
    out.write_text(json.dumps(payload, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Wrote {len(foods)} foods to {out.relative_to(root)}")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
