"""Builds assets/data/telangana_anganwadi_centres.json from the monthly
Anganwadi enrolment CSV of the Telangana Women Development and Child Welfare
Department (Open Data Telangana, Government Open Data License - India).

Only centre names and codes are kept, grouped by district > ICDS project >
sector. The enrolment COUNTS in the file are NOT copied (they are not needed,
and women's numbers per centre must not ship in the app).

Usage: python tool/make_telangana_centres.py <csv> [<month YYYY-MM>]
Run with python -I when the CSV came from the internet.
"""
import csv
import json
import re
import sys
from pathlib import Path

src = Path(sys.argv[1])
month = sys.argv[2] if len(sys.argv) > 2 else "unknown"
out = Path(__file__).resolve().parent.parent / "assets/data/telangana_anganwadi_centres.json"


def clean(s: str) -> str:
    s = re.sub(r"\s+", " ", (s or "").strip())
    return s


def nice(s: str) -> str:
    """UPPER CASE names become Title Case; mixed case is left as written."""
    s = clean(s)
    return s.title() if s.isupper() else s


tree = {}
seen = set()
with src.open(encoding="utf-8-sig", newline="") as f:
    for r in csv.DictReader(f):
        d, p = nice(r["D_Name"]), nice(r["Proj_Name"])
        sec, name = nice(r["Sec_NAme"]), nice(r["AWc_Name"])
        cid = clean(r["AWC_ID"])
        if not (d and p and sec and name and cid) or cid in seen:
            continue
        seen.add(cid)
        tree.setdefault(d, {}).setdefault(p, {}).setdefault(sec, []).append([cid, name])

for d in tree.values():
    for p in d.values():
        for lst in p.values():
            lst.sort(key=lambda x: (x[1].lower(), x[0]))

doc = {
    "source": "Telangana Women Development and Child Welfare Department, via Open Data Telangana "
              "(https://data.telangana.gov.in), Government Open Data License - India",
    "month": month,
    "note": "Names and codes only. May be out of date or incomplete. No coordinates.",
    "districts": dict(sorted(tree.items())),
}
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(json.dumps(doc, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
n = len(seen)
print(f"wrote {out} : {n} centres, {len(tree)} districts, "
      f"{sum(len(v) for v in tree.values())} projects, "
      f"{sum(len(s) for v in tree.values() for s in v.values())} sectors, "
      f"{out.stat().st_size} bytes")
