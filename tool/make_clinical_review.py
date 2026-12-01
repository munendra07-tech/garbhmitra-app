"""Clinical review workbook for GarbhMitra (ENGLISH ONLY).

Owner decision, 11 Nov 2026: the clinical review is done in English first.
Telugu and Hindi health wording is translated again from the APPROVED
English afterwards, and then checked by a health professional who reads
that language.

Run from the project folder:
    python tool/make_clinical_review.py <version> <date>
Reads docs/translations/review_tracker.csv and lib/data/meal_ideas.dart and
writes docs/clinical_review/GarbhMitra_clinical_review_English.xlsx.
"""
import csv
import re
import sys
from pathlib import Path

from openpyxl import Workbook
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.worksheet.datavalidation import DataValidation

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs" / "clinical_review" / \
    "GarbhMitra_clinical_review_English.xlsx"
VERSION = sys.argv[1] if len(sys.argv) > 1 else "(see git log)"
DATE = sys.argv[2] if len(sys.argv) > 2 else "11 Nov 2026"

tracker = list(csv.DictReader(
    open(ROOT / "docs/translations/review_tracker.csv", encoding="utf-8-sig")))
health = [r for r in tracker if r["Category"] == "MEDICAL"]
# Items added after the first review sheets went out. They are numbered
# LAST so every earlier item keeps the number reviewers already know.
LATE_ITEMS = ("emergencyCardNotice", "workNotice", "rationNotice",
              "rationSourceBody", "rationHot", "rationEgg", "rationMilk",
              "rationWeek1", "rationWeek2", "rationWeek3", "rationWeek4",
              "rationSameEveryMonth", "rationAskWorker", "rationMandalNote",
              "rationTsSourceBody", "rationTsHot", "rationTsEgg", "rationTsMilk",
              "rationTsAtCentre", "rationTsCoverage", "rationTsEnrol",
              "rationApSourceBody", "rationApMonthly", "rationApMilk",
              "rationApKitNon", "rationApKitTribal", "rationApWhen",
              "rationOlderNote")
health.sort(key=lambda r: r["Id"] in LATE_ITEMS)  # stable: others keep order
content = [r for r in tracker
           if r["Part"] == "Content" and r["Category"] != "MEDICAL"]
foods = [r for r in content if r["Where it appears"].startswith("Food name")]
meals_by_name = {r["English"]: r for r in content
                 if r["Where it appears"].startswith("Meal idea")}
bag = [r for r in content
       if r["Where it appears"].startswith("Hospital bag item")]

# Each meal idea's foods, read from the app's own list.
meal_src = (ROOT / "lib/data/meal_ideas.dart").read_text(encoding="utf-8")
meals = []
for m in re.finditer(r"name:\s*'([^']*)',\s*needs:\s*\[([^\]]*)\]", meal_src,
                     re.S):
    needs = re.findall(r"'([^']*)'", m.group(2))
    meals.append((m.group(1), ", ".join(needs),
                  meals_by_name.get(m.group(1), {}).get("Id", "")))

# Foods deliberately not in the list (recorded in CLAUDE.md, 9 Nov 2026).
LEFT_OUT = [
    ("Liver", "Not listed: UK pregnancy advice says liver is very high in "
     "vitamin A."),
    ("Shark, swordfish, marlin, king mackerel", "Not listed: high mercury "
     "(US FDA fish advice, Oct 2021)."),
    ("Tuna", "Not listed: mercury; left for the dietitian to decide."),
    ("Raw or undercooked meat, fish and eggs", "Not listed."),
    ("Raw papaya and pineapple", "Not listed: left for the dietitian to "
     "decide."),
    ("Beef and pork", "Not listed: owner's decision."),
]

GROUPS = {
    "grains": "Grains and millets", "pulses": "Pulses and dals",
    "greens": "Green leafy vegetables", "vegetables": "Other vegetables",
    "fruits": "Fruits", "nutsSeeds": "Nuts and seeds",
    "dairy": "Milk and milk foods", "eggs": "Eggs", "chicken": "Chicken",
    "fish": "Fish and seafood", "meat": "Mutton and other meat",
}

ARIAL = "Arial"
HEAD_FILL = PatternFill("solid", fgColor="4E6B53")
INPUT_FILL = PatternFill("solid", fgColor="FFF2CC")
BAND_FILL = PatternFill("solid", fgColor="F3F6F2")
thin = Side(style="thin", color="BFBFBF")
BORDER = Border(left=thin, right=thin, top=thin, bottom=thin)
WRAP = Alignment(wrap_text=True, vertical="top")
DECISIONS = ["Approve as written", "Approve with my changes",
             "Remove this item", "Needs discussion", "Outside my expertise"]


def head(ws, row, values):
    for i, v in enumerate(values, 1):
        c = ws.cell(row=row, column=i, value=v)
        c.font = Font(name=ARIAL, bold=True, color="FFFFFF")
        c.fill = HEAD_FILL
        c.alignment = Alignment(wrap_text=True, vertical="center")
        c.border = BORDER


def area(where):
    w = where.split(":")[0].split(" (")[0]
    return {"Home screen": "Home", "Other": "Other screens",
            "Used on many screens": "Several screens"}.get(w, w)


wb = Workbook()

# ---------------------------------------------------------------- Read me
rm = wb.active
rm.title = "Read me"
rm.column_dimensions["A"].width = 26
rm.column_dimensions["B"].width = 100
lines = [
    ("GarbhMitra: clinical review (English)", None),
    ("", None),
    ("What this is", "GarbhMitra is a free, non-commercial Android app that "
     "helps pregnant women in India keep track of their pregnancy date, "
     "check-ups, the medicines their own doctor prescribed, food at home, "
     "and when to get help. It does not diagnose or prescribe. This "
     "workbook lists all the health wording and the food, meal and "
     "hospital-bag lists shown in the app, in English."),
    ("Why we need you", "None of this has been checked by a qualified "
     "health professional yet. The app shows it as draft until it is. "
     "Only wording you approve will be used. Telugu and Hindi versions "
     "will be made from the approved English afterwards."),
    ("Version", f"App content version {VERSION}, prepared {DATE}. Please "
     "review this version only."),
    ("", None),
    ("Tabs", f"Health wording ({len(health)} items): everything with health, "
     "safety, emergency, medicine or pregnancy-date meaning, including the "
     f"Learn topics. Food list ({len(foods)} foods, plus foods left out on "
     f"purpose). Meal ideas ({len(meals)}). Hospital bag ({len(bag)} "
     "suggested items). Summary counts your decisions; Sign-off is for "
     "your details."),
    ("Who should review", "Health wording: a doctor, obstetrician, "
     "nurse-midwife or other qualified clinician. Food list and meal "
     "ideas: a dietitian or nutritionist (or the clinician). Hospital "
     "bag: a doctor, nurse or midwife. You may review only some tabs; "
     "choose 'Outside my expertise' for the rest."),
    ("How to fill a row", "1. Read the text.  2. Choose a Decision from "
     "the drop-down list.  3. If you choose 'Approve with my changes', "
     "write the full corrected wording in 'Your corrected wording'.  "
     "4. Add any reason or reference in 'Comments'. Only the yellow cells "
     "need filling."),
    ("Decisions", "Approve as written: correct, safe and clear for "
     "pregnant women in India.  Approve with my changes: correct once your "
     "wording is used.  Remove this item: should not be in the app.  "
     "Needs discussion: you are unsure or need to talk to us.  Outside my "
     "expertise: leave it for another reviewer."),
    ("What to check", "Is it medically correct and current for India? Is "
     "it safe, with nothing that could delay care? Is anything important "
     "missing or wrong? Is it simple and calm, not frightening, in words a "
     "woman with little schooling would understand? For foods and meals: "
     "is anything unsafe in pregnancy, or should anything carry a note?"),
    ("Please keep", "Words in curly brackets such as {weeks}, {date}, "
     "{name} or {number}: the app fills them in. Keep them in your "
     "corrected wording. Keep the emergency number 112 wherever it "
     "appears. The app must never tell anyone to start, stop or change a "
     "medicine, and must not give diet plans or portions."),
    ("Sources", "Learn topics are based on WHO guidance, the Indian "
     "Ministry of Health and Family Welfare (PMSMA, MCP card, NCDC heat "
     "advice) and UK public health advice, written in our own words. The "
     "app shows the sources under each point. Ask us for the full list "
     "if helpful."),
    ("When you finish", "Fill in the 'Sign-off' tab and send this file "
     "back. The 'Summary' tab counts your decisions automatically."),
    ("Privacy", "This file contains no patient information. Please do not "
     "add any."),
    ("", None),
    ("Example row (not a real item)", None),
]
r = 1
for label, text in lines:
    a = rm.cell(row=r, column=1, value=label)
    a.font = Font(name=ARIAL, bold=True, size=14 if r == 1 else 10)
    a.alignment = WRAP
    if text:
        b = rm.cell(row=r, column=2, value=text)
        b.font = Font(name=ARIAL, size=10)
        b.alignment = WRAP
    r += 1
for label, text in [
        ("Text", "Drink plenty of water every day."),
        ("Decision", "Approve with my changes"),
        ("Your corrected wording", "Drink water through the day, unless "
         "your doctor has told you to limit fluids."),
        ("Comments", "Some women are told to limit fluids.")]:
    rm.cell(row=r, column=1, value=label).font = Font(name=ARIAL, italic=True)
    c = rm.cell(row=r, column=2, value=text)
    c.font = Font(name=ARIAL, italic=True)
    c.alignment = WRAP
    if label != "Text":
        c.fill = INPUT_FILL
    r += 1


# ------------------------------------------------------------ Review tabs
def review_tab(title, prefix, columns, widths, items, start_row=2):
    """[items] are lists of cell values for the given [columns]."""
    ws = wb[title] if title in wb.sheetnames else wb.create_sheet(title)
    cols = ["No."] + columns + ["Decision", "Your corrected wording",
                                "Comments", "Tracker ID"]
    head(ws, start_row - 1, cols)
    for i, w in enumerate([8] + widths + [24, 50, 35, 14], 1):
        ws.column_dimensions[ws.cell(row=1, column=i).column_letter].width = w
    dv = DataValidation(type="list",
                        formula1='"' + ",".join(DECISIONS) + '"',
                        allow_blank=True, showDropDown=False)
    dv.error = "Please choose a decision from the list."
    dv.errorTitle = "Decision"
    ws.add_data_validation(dv)
    dec_col = len(columns) + 2
    for n, item in enumerate(items, 1):
        rr = start_row + n - 1
        *values, tracker_id = item
        vals = [f"{prefix}-{n:03d}", *values, "", "", "", tracker_id]
        for ci, v in enumerate(vals, 1):
            c = ws.cell(row=rr, column=ci, value=v)
            c.alignment = WRAP
            c.border = BORDER
            c.font = Font(name=ARIAL, size=10)
            if n % 2 == 0:
                c.fill = BAND_FILL
        for ci in (dec_col, dec_col + 1, dec_col + 2):
            ws.cell(row=rr, column=ci).fill = INPUT_FILL
        dv.add(ws.cell(row=rr, column=dec_col))
    if start_row == 2:
        ws.freeze_panes = ws.cell(row=start_row, column=2)
    ws.sheet_view.zoomScale = 90
    ws.page_setup.orientation = "landscape"
    ws.page_setup.fitToWidth = 1
    ws.page_setup.fitToHeight = 0
    ws.sheet_properties.pageSetUpPr.fitToPage = True
    ws.print_title_rows = f"{start_row - 1}:{start_row - 1}"
    last = start_row + len(items) - 1
    return ws, dec_col, start_row, last


tabs = []
ws, *rest = review_tab(
    "Health wording", "HW", ["Area", "Where it appears", "Text to review"],
    [18, 28, 70],
    [[area(h["Where it appears"]), h["Where it appears"], h["English"],
      h["Id"]] for h in health])
ws.auto_filter.ref = f"A1:{ws.cell(row=1, column=8).column_letter}{rest[2]}"
tabs.append((ws, *rest))

ws, *rest = review_tab(
    "Food list", "FD", ["Food group", "Food name"], [22, 40],
    [[GROUPS.get(f["Where it appears"].split("(")[-1].rstrip(")"),
                 f["Where it appears"]), f["English"], f["Id"]]
     for f in foods])
ws.auto_filter.ref = f"A1:G{rest[2]}"
tabs.append((ws, *rest))
# Foods left out on purpose, below the list.
lo = rest[2] + 3
ws.cell(row=lo - 1, column=1, value="Foods left out on purpose: do you "
        "agree?").font = Font(name=ARIAL, bold=True)
ws2, *rest2 = review_tab(
    "Food list", "LO", ["Food", "Why it is not listed"], [22, 40],
    [[name, why, ""] for name, why in LEFT_OUT], start_row=lo + 1)
tabs.append((ws2, *rest2))

ws, *rest = review_tab(
    "Meal ideas", "ML", ["Meal idea", "Foods it uses"], [34, 50],
    [[name, needs, tid] for name, needs, tid in meals])
ws.auto_filter.ref = f"A1:G{rest[2]}"
tabs.append((ws, *rest))

ws, *rest = review_tab(
    "Hospital bag", "HB", ["For", "Suggested item"], [14, 60],
    [["Baby" if "baby" in b["Where it appears"] else "Mother",
      b["English"], b["Id"]] for b in bag])
tabs.append((ws, *rest))

# ---------------------------------------------------------------- Summary
sm = wb.create_sheet("Summary")
labels = ["Health wording", "Food list", "Foods left out", "Meal ideas",
          "Hospital bag"]
sm.column_dimensions["A"].width = 26
for i in range(len(labels)):
    sm.column_dimensions[sm.cell(row=1, column=i + 2).column_letter].width = 16
head(sm, 1, ["Decision"] + labels)
for i, d in enumerate(DECISIONS + ["Not yet decided"], 2):
    sm.cell(row=i, column=1, value=d).font = Font(name=ARIAL)
    for j, (ws, dec_col, first, last) in enumerate(tabs, 2):
        letter = ws.cell(row=1, column=dec_col).column_letter
        rng = f"'{ws.title}'!${letter}${first}:${letter}${last}"
        f = (f"=COUNTBLANK({rng})" if d == "Not yet decided"
             else f'=COUNTIF({rng},"{d}")')
        sm.cell(row=i, column=j, value=f).font = Font(name=ARIAL)
total_row = len(DECISIONS) + 3
sm.cell(row=total_row, column=1, value="Total items").font = Font(
    name=ARIAL, bold=True)
for j in range(2, len(labels) + 2):
    letter = sm.cell(row=1, column=j).column_letter
    sm.cell(row=total_row, column=j,
            value=f"=SUM({letter}2:{letter}{total_row - 1})").font = Font(
        name=ARIAL, bold=True)
sm.cell(row=total_row + 2, column=1, value=(
    f"Items: health wording {len(health)}, foods {len(foods)}, foods left "
    f"out {len(LEFT_OUT)}, meal ideas {len(meals)}, hospital bag "
    f"{len(bag)}. The counts update as decisions are chosen.")).font = Font(
    name=ARIAL, italic=True)

# --------------------------------------------------------------- Sign-off
so = wb.create_sheet("Sign-off")
so.column_dimensions["A"].width = 34
for col in "BC":
    so.column_dimensions[col].width = 40
head(so, 1, ["", "Reviewer 1", "Reviewer 2 (if any)"])
fields = ["Full name", "Qualification", "Registration number (optional)",
          "Place of work (optional)", "Tabs you reviewed",
          "Date review finished", "Signature (or typed name)"]
for i, f in enumerate(fields, 2):
    so.cell(row=i, column=1, value=f).font = Font(name=ARIAL, bold=True)
    for j in (2, 3):
        c = so.cell(row=i, column=j)
        c.fill = INPUT_FILL
        c.border = BORDER
        c.font = Font(name=ARIAL)
stmt = len(fields) + 3
so.cell(row=stmt, column=1, value="Statement").font = Font(
    name=ARIAL, bold=True)
c = so.cell(row=stmt, column=2, value=(
    "By signing, I confirm that I reviewed the rows marked with my "
    "decision in the tabs I named, and that the items I approved are, to "
    "the best of my knowledge, medically correct and suitable as general "
    "information for pregnant women in India. I understand the app does "
    "not replace antenatal care."))
c.font = Font(name=ARIAL)
c.alignment = WRAP
so.merge_cells(start_row=stmt, start_column=2, end_row=stmt, end_column=3)
so.row_dimensions[stmt].height = 75

order = ["Read me", "Health wording", "Food list", "Meal ideas",
         "Hospital bag", "Summary", "Sign-off"]
wb._sheets = [wb[n] for n in order]
wb.active = 0
# Excel and LibreOffice work the counts out when the file opens.
wb.calculation.fullCalcOnLoad = True
OUT.parent.mkdir(parents=True, exist_ok=True)
wb.save(OUT)
print("wrote", OUT, "health", len(health), "foods", len(foods), "meals",
      len(meals), "bag", len(bag))
