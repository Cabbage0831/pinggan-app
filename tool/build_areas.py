"""Build assets/data/areas.json: Malaysian states and districts.

Usage (from pinggan_app/):
    python tool/build_areas.py <path to lookup_premise.csv>

Download lookup_premise.csv from
https://storage.data.gov.my/pricecatcher/lookup_premise.csv (OpenDOSM,
CC BY 4.0). Names are copied exactly, so the district a user picks matches
the district medians in the nightly price files.
"""

import csv
import json
import sys
from pathlib import Path


def main(lookup: str) -> None:
    areas: dict[str, set[str]] = {}
    for r in csv.DictReader(open(lookup, encoding="utf-8")):
        state, district = r["state"].strip(), r["district"].strip()
        if state and district:
            areas.setdefault(state, set()).add(district)

    out = Path(__file__).resolve().parent.parent / "assets" / "data" / "areas.json"
    payload = {
        "source": "OpenDOSM PriceCatcher premise lookup (CC BY 4.0)",
        "states": [{"name": s, "districts": sorted(areas[s])} for s in sorted(areas)],
    }
    out.write_text(json.dumps(payload, indent=1, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"Wrote {len(areas)} states, {sum(map(len, areas.values()))} districts")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
