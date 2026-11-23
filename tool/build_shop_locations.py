"""Build assets/data/shop_locations.json from tool/shop_locations.csv.

Usage (from pinggan_app/):
    python tool/build_shop_locations.py

tool/shop_locations.csv holds PriceCatcher shops (premise code, name and
address from DOSM's premise lookup, CC BY 4.0) with coordinates found with
the OpenStreetMap geocoder (ODbL: credit "© OpenStreetMap contributors") or
checked by hand. It covers Selangor, Kuala Lumpur and Putrajaya.

Shops that priced no items in the period the CSV's last column counts
(items_priced_since_<date>) are left out: their prices are too old for the
app to use, so they shouldn't be offered as a favourite shop.

The app prefers the shops in the nightly price files, matched by premise
code, so names there are the latest. The names here let it offer shops in a
neighbouring state, whose price file it then downloads too.
"""

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "tool" / "shop_locations.csv"
OUT = ROOT / "assets" / "data" / "shop_locations.json"


def main() -> None:
    with SOURCE.open(encoding="utf-8-sig", newline="") as f:
        rows = list(csv.DictReader(f))
    priced = [c for c in rows[0] if c.startswith("items_priced_since_")]
    if len(priced) != 1:
        raise SystemExit("expected one items_priced_since_<date> column")
    since = priced[0].removeprefix("items_priced_since_")

    shops = {}
    dropped = 0
    for r in rows:
        if int(r[priced[0]] or 0) == 0:
            dropped += 1
            continue
        code = int(r["premise_code"])
        lat, lng = float(r["latitude"]), float(r["longitude"])
        # Peninsular Malaysia, roughly: catches a swapped or mistyped pair.
        if not (1 <= lat <= 7.5 and 99 <= lng <= 105):
            raise SystemExit(f"premise {code}: {lat}, {lng} is outside Malaysia")
        if code in shops:
            raise SystemExit(f"premise {code} is listed twice")
        shops[str(code)] = {
            "name": " ".join(r["store"].split()),
            "type": r["type"],
            "district": r["district"],
            "state": r["state"],
            "lat": round(lat, 6),
            "lng": round(lng, 6),
            "address": " ".join(r["address"].split()),
        }

    OUT.write_text(
        json.dumps(
            {
                "source": "DOSM PriceCatcher premises (CC BY 4.0); coordinates "
                "© OpenStreetMap contributors (ODbL) or checked by hand",
                "pricedSince": since,
                "shops": dict(sorted(shops.items(), key=lambda kv: int(kv[0]))),
            },
            ensure_ascii=False,
            indent=1,
        )
        + "\n",
        encoding="utf-8",
    )
    print(f"{len(shops)} shops written, {dropped} with no prices since {since} left out")


if __name__ == "__main__":
    main()
