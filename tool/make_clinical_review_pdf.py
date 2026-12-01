"""Printable clinical review (English) for doctors and dietitians.

Run from the project folder:
    python tool/make_clinical_review_pdf.py <version> <date>
Reads the same data as tool/make_clinical_review.py (review_tracker.csv
and lib/data/meal_ideas.dart), so item numbers (HW-, FD-, LO-, ML-, HB-)
match the Excel workbook. Writes
docs/clinical_review/GarbhMitra_clinical_review_English.pdf.

The terms list and the questions only describe what the APP says and ask
the reviewer; they make no medical claims of their own.
"""
import csv
import datetime
import json
import re
import sys
from pathlib import Path
from xml.sax.saxutils import escape

from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import cm
from reportlab.platypus import (PageBreak, Paragraph,
                                SimpleDocTemplate, Spacer, Table, TableStyle)

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "reviewer_portal" / "tools"))
import evidence as ev  # noqa: E402  (the evidence checker; read-only use)

SRC, EV_ITEMS = ev.load()
EV = {it["id"]: it for it in EV_ITEMS}
EV_DATE = datetime.date.today()
SHORT = {
    "mohfw-booklet-expecting-mothers": "MoHFW booklet for expecting mothers (India)",
    "mohfw-cho-mh-2022": "MoHFW maternal health booklet for CHOs (India)",
    "mohfw-pmsma-site": "MoHFW PMSMA site (India)",
    "mohfw-mcp-card-2018": "MCP card 2018 (India)",
    "ncdc-heat-pregnancy-2026": "NCDC heat and pregnancy leaflet 2026 (India)",
    "ncdc-heat-pregnancy-guidance": "NCDC heat and pregnancy guidance (India)",
    "who-anc-2016-news": "WHO antenatal care 2016",
    "who-pa-2020": "WHO physical activity guidelines 2020",
    "who-pa-factsheet": "WHO physical activity fact sheet 2026",
    "uk-cmo-pregnancy-pa": "UK Chief Medical Officers",
    "nhs-tiredness-sleep": "UK public-sector advice (sleep)",
    "nhs-stillbirth-prevention": "UK public-sector advice (stillbirth)",
    "nhs-exercise": "UK public-sector advice (exercise)",
    "nhs-foods-to-avoid": "UK public-sector advice (foods)",
    "fda-raw-milk": "US FDA raw milk",
    "fda-fish-advice": "US FDA fish advice",
}
REL = {"supports": "supports", "differs": "differs", "contradicts": "contradicts",
       "context": "related"}
SKIP_FLAGS = ("PASSAGE LOCATION NOT RECORDED",)


def nice(label):
    """Readable status text; keeps WHO in capitals."""
    return label.capitalize().replace("who ", "WHO ")
OUT = ROOT / "docs" / "clinical_review" / \
    "GarbhMitra_clinical_review_English.pdf"
VERSION = sys.argv[1] if len(sys.argv) > 1 else "(see git log)"
DATE = sys.argv[2] if len(sys.argv) > 2 else ""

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
bag = [r for r in content
       if r["Where it appears"].startswith("Hospital bag item")]
meal_src = (ROOT / "lib/data/meal_ideas.dart").read_text(encoding="utf-8")
meals = [(m.group(1), ", ".join(re.findall(r"'([^']*)'", m.group(2))))
         for m in re.finditer(r"name:\s*'([^']*)',\s*needs:\s*\[([^\]]*)\]",
                              meal_src, re.S)]
LEFT_OUT = [
    ("Liver", "Not listed: UK pregnancy advice says liver is very high in "
     "vitamin A."),
    ("Shark, swordfish, marlin, king mackerel", "Not listed: high mercury "
     "(US FDA fish advice, Oct 2021)."),
    ("Tuna", "Not listed: mercury; left for the dietitian to decide."),
    ("Raw or undercooked meat, fish and eggs", "Not listed."),
    ("Raw papaya and pineapple", "Not listed: left for the dietitian to "
     "decide."),
    ("Beef and pork", "Not listed: developer's decision."),
]
GROUPS = {
    "grains": "Grains and millets", "pulses": "Pulses and dals",
    "greens": "Green leafy vegetables", "vegetables": "Other vegetables",
    "fruits": "Fruits", "nutsSeeds": "Nuts and seeds",
    "dairy": "Milk and milk foods", "eggs": "Eggs", "chicken": "Chicken",
    "fish": "Fish and seafood", "meat": "Mutton and other meat",
}

# Medical terms used in the app: what the APP says, with the item numbers
# where it appears. The reviewer confirms or corrects.
TERMS = [
    ("Antenatal check-up", "First check-up ideally in the first 12 weeks; "
     "WHO advises at least 8 check-ups; blood pressure, weight, blood and "
     "urine tests are usually done.", "HW-066, 067, 071"),
    ("Free check-up on the 9th (PMSMA)", "Designated government health "
     "centres give a free check-up on the 9th of every month to women in "
     "the 4th to 9th month.", "HW-069, 137"),
    ("Ultrasound scan", "One scan before 24 weeks is recommended. A due "
     "date from a scan is preferred over the app's estimate.",
     "HW-011, 012, 072"),
    ("MCP card (Mother and Child Protection card)", "Take it to every "
     "check-up. The app can keep photos of it on the phone.", "HW-073"),
    ("ASHA worker, ANM", "Named as people to ask and to call; their "
     "numbers can be saved in the birth plan.", "HW-006, 045, 061"),
    ("Last period date and due date", "The app counts weeks from the first "
     "day of the last period and estimates the due date as 280 days (40 "
     "weeks) later, always labelled \"estimate only; follow your doctor's "
     "date\". A last period date more than 294 days ago is flagged.",
     "HW-010 to 015, 051, 063"),
    ("Blood pressure: systolic and diastolic, mmHg", "Recorded only if her "
     "doctor asked her to take readings. Saved as typed; the app never says "
     "whether a reading is normal.", "HW-055 to 059"),
    ("Blood sugar, mg/dL (fasting, after a meal, other time)", "Same rule: "
     "recorded as typed, never judged.", "HW-055, 058, 060"),
    ("Contraction", "The timer records start and end times, length and the "
     "gap since the one before. It never says when to go to hospital.",
     "HW-061"),
    ("Moderate activity, 150 minutes a week", "Breathing faster but still "
     "able to talk; muscle work twice a week; start slowly if inactive.",
     "HW-099 to 109"),
    ("Sleeping on the side from 28 weeks; stillbirth", "Go to sleep on the "
     "side, not the back; either side is fine; left side mentioned from "
     "Indian heat advice.", "HW-077 to 080"),
    ("Low mood", "Sleeping badly plus feeling hopeless or losing interest: "
     "talk to the doctor.", "HW-094"),
    ("Heat and pregnancy", "Rest, shade, water; get help quickly for "
     "dizziness, headache or the baby moving less than usual in hot "
     "weather.", "HW-086, 118, 122, 123, 126"),
    ("Unpasteurised milk, paneer", "UK advice to avoid raw milk; boiled "
     "milk at home noted for a dietitian to confirm.", "HW-140"),
    ("Vitamin A (liver), mercury (fish), oily fish", "Liver and "
     "high-mercury fish are left out of the food list; UK limit of 2 "
     "portions of oily fish a week.", "HW-143, 144"),
    ("Emergency number 112", "Shown on Warning Signs, the lock screen, "
     "About, Share with family and health notices.",
     "HW-004, 007, 020, 052, 127, 146"),
    ("Medicines", "The app only records what is written on her "
     "prescription; it never suggests, starts, stops or changes a "
     "medicine or dose.", "HW-022 to 044"),
]

# Questions where we need the reviewer's decision or clarification.
QUESTIONS = [
    "Warning signs: the app's list is deliberately empty (HW-147). Which "
    "warning signs, in plain words, should pregnant women in India be told "
    "to act on, and what should each one say to do?",
    "Emergency numbers: the app shows 112. Should it also show 108 "
    "(ambulance) and 102 (free transport for pregnant women in many "
    "states)? Are these correct for Andhra Pradesh and other states?",
    "Free check-ups (HW-069, 137): is the wording about the 9th of every "
    "month, designated centres and the 4th to 9th month correct and current?",
    "Check-ups (HW-066, 067, 071, 072): do these match current Indian "
    "practice (the MCP card schedule)? Should anything be added, for "
    "example tests or vaccines that every woman is offered?",
    "Sleeping position (HW-077 to 080): is this suitable for Indian women, "
    "and is the stillbirth sentence worded kindly enough?",
    "Activity (HW-095 to 127): are the amounts and the \"when to stop\" "
    "points right for Indian women, including those doing heavy or "
    "outdoor work?",
    "Food safety (HW-140 to 144) and the foods left out (LO-001 to 006): "
    "should raw papaya, pineapple and tuna be listed, avoided or carry a "
    "note? Is UK and US advice suitable here, or is there Indian guidance "
    "to use instead?",
    "Readings (HW-055 to 060): are mmHg and mg/dL the right units for "
    "India? Should the screen tell women anything more, without the app "
    "judging their numbers?",
    "Contraction timer (HW-061): should it give any guidance on when to "
    "go to hospital, or keep pointing women to their own carers?",
    "Placeholders: the week-by-week text (HW-145) and the topic "
    "\"Questions to ask your doctor\" (HW-139) are empty. What should they "
    "cover?",
    "Hospital bag (HB-001 to 014): anything missing, unsafe or "
    "unnecessary for Indian government and private hospitals?",
    "Anything else in the app that worries you, or a feature that would "
    "help the women you see?",
]

# --------------------------------------------------------------- styles
ss = getSampleStyleSheet()
INK = colors.HexColor("#2F3B32")
SAGE = colors.HexColor("#4E6B53")
SOFT = colors.HexColor("#E7EEE4")
GREY = colors.HexColor("#55655A")
LINE = colors.HexColor("#BFBFBF")
H1 = ParagraphStyle("h1", parent=ss["Title"], fontName="Helvetica-Bold",
                    fontSize=20, textColor=SAGE, alignment=0, spaceAfter=6)
H2 = ParagraphStyle("h2", parent=ss["Heading2"], fontName="Helvetica-Bold",
                    fontSize=14, textColor=SAGE, spaceBefore=10,
                    spaceAfter=6)
H3 = ParagraphStyle("h3", parent=ss["Heading3"], fontName="Helvetica-Bold",
                    fontSize=11, textColor=INK, spaceBefore=8, spaceAfter=4,
                    keepWithNext=1)
BODY = ParagraphStyle("body", parent=ss["BodyText"], fontName="Helvetica",
                      fontSize=10, leading=14, textColor=INK)
SMALL = ParagraphStyle("small", parent=BODY, fontSize=8.5, leading=11)
WHERE = ParagraphStyle("where", parent=BODY, fontSize=7.5, leading=9.5,
                       textColor=GREY)
CELL = ParagraphStyle("cell", parent=BODY, fontSize=9.5, leading=12.5)
HEADC = ParagraphStyle("headc", parent=BODY, fontName="Helvetica-Bold",
                       fontSize=9, leading=11, textColor=colors.white)
EVID = ParagraphStyle("evid", parent=BODY, fontSize=7.5, leading=9.5,
                      textColor=INK, backColor=colors.HexColor("#EEF3F8"),
                      borderPadding=(2, 2, 2, 2), spaceBefore=3)
BOXES = "[&nbsp;&nbsp;] Approve<br/>[&nbsp;&nbsp;] Change<br/>[&nbsp;&nbsp;] Remove"


def p(text, style=BODY):
    return Paragraph(escape(text), style)


def table(rows, widths, head):
    t = Table([[Paragraph(h, HEADC) for h in head]] + rows, colWidths=widths,
              repeatRows=1)
    t.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), SAGE),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("GRID", (0, 0), (-1, -1), 0.4, LINE),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, SOFT]),
        ("TOPPADDING", (0, 0), (-1, -1), 4),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
    ]))
    return t


def src_entry(s):
    name = SHORT.get(s["source_id"], SRC[s["source_id"]]["organisation"])
    loc = "" if s["locator"] == "not recorded" else ", " + s["locator"][:42]
    tag = REL[s["relation"]] + ("" if s["passage_verified"] else
                                ", NOT verified")
    return escape(f"{name}{loc} ({tag})")


def ev_note(item_id):
    """One compact evidence paragraph for an item, or None."""
    it = EV.get(item_id)
    if not it:
        return None
    parts = []
    for c in it["claims"]:
        pre = f"<b>{escape(c['id'].split('.')[-1])}:</b> " \
            if len(it["claims"]) > 1 else ""
        if not c.get("evidence_needed", True):
            parts.append(pre + "<i>Wording check only: no outside health "
                         "claim.</i>")
            continue
        labels = ev.claim_labels(it, c, SRC)
        flags = [f for f in ev.claim_flags(c, SRC, EV_DATE)
                 if not f.startswith(SKIP_FLAGS)]
        ind = [src_entry(x) for x in c["sources"]
               if SRC[x["source_id"]]["country"] == "India"]
        oth = [src_entry(x) for x in c["sources"]
               if SRC[x["source_id"]]["country"] != "India"]
        t = pre + "<b>Status:</b> " + escape(" | ".join(
            nice(l) for l in labels))
        t += "<br/><b>India:</b> " + ("; ".join(ind) if ind else
                                      "<font color='#9A2B00'><b>none "
                                      "found</b></font>")
        if oth:
            t += "<br/><b>Other:</b> " + "; ".join(oth)
        for cf in c.get("conflicts", []):
            if cf["status"].startswith("OPEN"):
                t += ("<br/><font color='#9A2B00'><b>Sources disagree:</b> "
                      + escape(cf["what"]) + "</font>")
        shown = [f for f in flags if not f.startswith(
            ("DISAGREEMENT", "NO INDIAN"))]
        if shown:
            txt = "; ".join(f.capitalize() for f in shown)
            for sid, nm in SHORT.items():
                txt = txt.replace(f"({sid})", f"({nm})")
            t += "<br/><b>Notes:</b> " + escape(txt)
        parts.append(t)
    return "<br/>".join(parts)


def decision_rows(items):
    """items: (id, where, text). Comments column left blank to write in."""
    rows = []
    for i, w, t in items:
        cell = [Paragraph(escape(w), WHERE), Paragraph(escape(t), CELL)]
        note = ev_note(i)
        if note:
            cell.append(Paragraph(note, EVID))
        rows.append([p(i, CELL), cell, Paragraph(BOXES, SMALL), ""])
    return rows


def group_of(where):
    parts = where.split(":")
    if parts[0].strip() == "Learn" and len(parts) > 1:
        return "Learn: " + parts[1].strip()
    return parts[0].split(" (")[0].strip()


story = []
story.append(Paragraph("GarbhMitra: clinical review", H1))
story.append(p(f"All health wording, food, meal and hospital-bag lists in "
               f"the app, in English, plus the draft medicine records and "
               f"nutrition statements prepared for review. Content version {VERSION}"
               f"{', prepared ' + DATE if DATE else ''}.", SMALL))
story.append(Spacer(1, 8))
for text in [
    "GarbhMitra is a free, non-commercial Android app for pregnant women in "
    "India. It helps them keep track of their pregnancy date, check-ups, "
    "the medicines their own doctor prescribed, food at home, and when to "
    "get help. It works offline in English, Telugu and Hindi. It does not "
    "diagnose or prescribe.",
    "None of the health wording has been reviewed by a qualified health "
    "professional yet, and the app marks it as draft. Only wording you "
    "approve will be used. Telugu and Hindi will be translated from the "
    "approved English afterwards.",
]:
    story.append(p(text))
    story.append(Spacer(1, 4))
story.append(Paragraph("How to respond", H2))
for i, text in enumerate([
    "Read section 1 (terms), answer the questions in section 2, and look "
    "at section 2A (what the evidence shows, and where sources disagree).",
    "Under each health item you will find an evidence note: what Indian "
    "official documents say first, then WHO and other organisations, "
    "where they disagree, and what is missing. It was prepared by an AI "
    "assistant as a reading aid. It is not an approval, and no "
    "organisation named in it has reviewed or approved GarbhMitra.",
    "Sections 4A (medicine records) and 4B (nutrition statements) are "
    "DRAFTS for professional review. They are not advice. They say only what "
    "one source says, and never that a medicine or food is safe or unsafe. "
    "Please judge whether each summary is accurate and suitable to keep as "
    "a draft reference.",
    "In sections 3 and 4, tick Approve, Change or Remove for each item. "
    "For Change, write the corrected wording in Comments.",
    "Words in curly brackets such as {weeks}, {date} or {number} are filled "
    "in by the app; please keep them. Please keep 112 wherever it appears.",
    "The app must never tell anyone to start, stop or change a medicine, "
    "and does not give diet plans or portions.",
    "Sign the last page and return a scan or photo to "
    "garbhmitra.feedback@gmail.com. You may review only the parts within "
    "your expertise. The item numbers match the Excel workbook, if you "
    "prefer to answer there.",
], 1):
    story.append(p(f"{i}. {text}"))
story.append(Spacer(1, 4))
story.append(p("This document contains no patient information.", SMALL))

story.append(PageBreak())
story.append(Paragraph("1. Medical terms used in the app", H2))
story.append(p("What the app currently says about each term, and where. "
               "Please confirm, correct or add.", SMALL))
story.append(Spacer(1, 4))
story.append(table(
    [[p(t, CELL), p(how, CELL), p(where, SMALL), ""] for t, how, where in
     TERMS],
    [3.8 * cm, 7.4 * cm, 2.4 * cm, 4.4 * cm],
    ["Term", "What the app says", "Items", "Your comment"]))

story.append(Paragraph("2. Questions for you", H2))
story.append(table(
    [[p(f"Q{i}", CELL), p(q, CELL), ""] for i, q in enumerate(QUESTIONS, 1)],
    [1.2 * cm, 10.0 * cm, 6.8 * cm],
    ["No.", "Question", "Your answer"]))

def glance():
    out = [PageBreak(), Paragraph("2A. What the evidence shows, at a glance",
                                  H2),
           p("Indian official guidance was searched first. WHO and other "
             "organisations are shown as support, or on their own only where "
             "nothing Indian was found. Where sources disagree we have not "
             "chosen a side: that is for you.", SMALL), Spacer(1, 4)]
    lab, n_claims, need, indian, other, none = {}, 0, 0, 0, 0, 0
    conflicts, no_src, non_ind = [], [], []
    for it in EV_ITEMS:
        for c in it["claims"]:
            n_claims += 1
            ls = ev.claim_labels(it, c, SRC)
            for l in ls:
                lab[l] = lab.get(l, 0) + 1
            for cf in c.get("conflicts", []):
                if cf["status"].startswith("OPEN"):
                    conflicts.append((c["id"], cf["what"]))
            if not c.get("evidence_needed", True):
                continue
            need += 1
            ok = [x for x in c["sources"] if x["passage_verified"]
                  and x["relation"] == "supports"]
            if any(SRC[x["source_id"]]["country"] == "India" for x in ok):
                indian += 1
            elif ok:
                other += 1
                non_ind.append(c["id"].replace(".a", ""))
            else:
                none += 1
                no_src.append(c["id"].replace(".a", ""))
    out.append(p(f"{n_claims} statements were looked at. {need} of them make "
                 f"a health claim: {indian} have Indian official support, "
                 f"{other} are supported only by WHO or other countries' "
                 f"guidance, and {none} have no source on file.", CELL))
    out.append(Spacer(1, 4))
    rows = [[p(nice(k), CELL), p(str(v), CELL)] for k, v in
            sorted(lab.items(), key=lambda kv: -kv[1])]
    out.append(table(rows, [11 * cm, 3 * cm], ["Status", "Statements"]))
    out.append(p("Statuses are worked out from the evidence on file. "
                 "\"Aligned with WHO guidance\" means only that our wording "
                 "matches a WHO document we read. WHO has not seen or "
                 "approved anything. No statement is clinically reviewed "
                 "until a named professional records that.", SMALL))
    out.append(Paragraph("Where the sources disagree (please decide)", H3))
    out.append(table(
        [[p(i, CELL), p(w, CELL), ""] for i, w in conflicts],
        [2.0 * cm, 10.0 * cm, 6.0 * cm], ["Item", "Disagreement",
                                          "Your decision"]))
    out.append(Paragraph("No source found", H3))
    out.append(p(", ".join(no_src) or "none", CELL))
    out.append(Paragraph("Only WHO or other countries' guidance found "
                         "(nothing Indian)", H3))
    out.append(p(", ".join(non_ind) or "none", SMALL))
    return out


story.extend(glance())
story.append(PageBreak())
story.append(Paragraph(f"3. Health wording ({len(health)} items)", H2))
story.append(p("Grouped by where it appears in the app. Numbers HW-001 to "
               f"HW-{len(health):03d} match the workbook.", SMALL))
groups = {}
for n, r in enumerate(health, 1):
    groups.setdefault(group_of(r["Where it appears"]), []).append(
        (f"HW-{n:03d}", r["Where it appears"], r["English"]))
widths = [1.9 * cm, 9.3 * cm, 2.4 * cm, 4.4 * cm]
for name, items in groups.items():
    story.append(Paragraph(escape(name), H3))
    story.append(table(decision_rows(items), widths,
                       ["No.", "Text", "Decision", "Comments"]))

story.append(PageBreak())
story.append(Paragraph("4. Food, meals and hospital bag", H2))
story.append(p("Best reviewed by a dietitian (food and meals) and a doctor, "
               "nurse or midwife (hospital bag). The app shows these as "
               "lists only, with no portions or health claims.", SMALL))
def lo_note(lid):
    it = EV.get("LO-ALL")
    for c in (it or {}).get("claims", []):
        if c["id"] == lid:
            srcs = [src_entry(x) for x in c["sources"]]
            return ("<b>Evidence:</b> " + ("; ".join(srcs) if srcs else
                    "<font color='#9A2B00'><b>no source on file</b></font>")
                    + "<br/>" + escape(" ".join(c["limitations"])))
    return None


story.append(Paragraph(f"Food list ({len(foods)} foods)", H3))
story.append(table(
    [[p(f"FD-{n:03d}", CELL),
      p(GROUPS.get(f["Where it appears"].split("(")[-1].rstrip(")"), ""),
        SMALL),
      p(f["English"], CELL), Paragraph(BOXES, SMALL), ""]
     for n, f in enumerate(foods, 1)],
    [1.9 * cm, 3.5 * cm, 4.6 * cm, 2.4 * cm, 5.6 * cm],
    ["No.", "Group", "Food", "Decision", "Comments"]))
story.append(Paragraph("Evidence for the food groups", H3))
fg_rows = []
for key, label in GROUPS.items():
    it = EV.get(f"FD-GROUP-{key}")
    if not it:
        continue
    c = it["claims"][0]
    fg_rows.append([p(label, CELL),
                    p(c["sources"][0]["passage_summary"] if c["sources"]
                      else "No source on file.", CELL),
                    p(c["limitations"][0] if c["limitations"] else "", SMALL)])
story.append(table(fg_rows, [3.6 * cm, 7.2 * cm, 7.2 * cm],
                   ["Food group", "What the Indian booklet says (MoHFW)",
                    "Limits"]))
story.append(p("The booklet names food groups, not each food, so every food "
               "above still needs your yes or no. No NIN nutrient data is "
               "used.", SMALL))
story.append(Paragraph("Foods left out on purpose: do you agree?", H3))
story.append(table(
    [[p(f"LO-{n:03d}", CELL), p(name, CELL),
      [p(why, CELL)] + ([Paragraph(lo_note(f"LO-{n:03d}"), EVID)]
                        if lo_note(f"LO-{n:03d}") else []),
      Paragraph("[&nbsp;&nbsp;] Agree<br/>[&nbsp;&nbsp;] Disagree", SMALL), ""]
     for n, (name, why) in enumerate(LEFT_OUT, 1)],
    [1.9 * cm, 3.7 * cm, 4.8 * cm, 2.4 * cm, 5.2 * cm],
    ["No.", "Food", "Why it is not listed", "Decision", "Comments"]))
story.append(Paragraph(f"Meal ideas ({len(meals)})", H3))
story.append(table(
    [[p(f"ML-{n:03d}", CELL), p(name, CELL), p(needs, SMALL),
      Paragraph(BOXES, SMALL), ""]
     for n, (name, needs) in enumerate(meals, 1)],
    [1.9 * cm, 4.3 * cm, 4.4 * cm, 2.4 * cm, 5.0 * cm],
    ["No.", "Meal idea", "Foods it uses", "Decision", "Comments"]))
mc = EV["ML-ALL"]["claims"][0]
story.append(p("Evidence: " + " ".join(mc["limitations"]), SMALL))
story.append(Paragraph(f"Hospital bag ({len(bag)} suggested items)", H3))
story.append(table(
    [[p(f"HB-{n:03d}", CELL),
      p("Baby" if "baby" in b["Where it appears"] else "Mother", SMALL),
      p(b["English"], CELL), Paragraph(BOXES, SMALL), ""]
     for n, b in enumerate(bag, 1)],
    [1.9 * cm, 1.9 * cm, 6.6 * cm, 2.4 * cm, 5.2 * cm],
    ["No.", "For", "Suggested item", "Decision", "Comments"]))

bc = EV["HB-ALL"]["claims"][0]
story.append(Paragraph(
    "<b>Evidence:</b> " + "; ".join(src_entry(x) for x in bc["sources"])
    + "<br/>" + escape(" ".join(bc["limitations"])), EVID))

# ------------------------------------------------ 4A medicines, 4B nutrition
PORTAL_DATA = Path(r"D:\garbhmitra-portal\website\src\data")
MED_JSON = PORTAL_DATA / "medicines.json"
NUT_JSON = PORTAL_DATA / "nutrition.json"


def bullets(items, style=SMALL):
    return [Paragraph(escape("\u2022 " + t), style) for t in items]


if MED_JSON.exists():
    meds_data = json.loads(MED_JSON.read_text(encoding="utf-8"))
    story.append(PageBreak())
    story.append(Paragraph(
        f"4A. Medicine information: draft records ({len(meds_data)})", H2))
    story.append(p(
        "DRAFT, PENDING_CLINICAL_REVIEW. Each record shows what ONE source "
        "says about an ingredient in pregnancy. It does not say any medicine "
        "is safe or unsafe, never tells anyone to start, stop or change a "
        "medicine, and is not shown to women. Twelve records come from US "
        "FDA drug labels read through the public openFDA service (public "
        "domain); two come from the Indian Ministry of Health's 'Booklet for "
        "expecting mothers'. The ingredient list is a starter list chosen by "
        "an AI assistant: please add, remove or change ingredients. "
        "Summaries were written by an AI assistant and have not been checked "
        "by a clinician. Indian brands, strengths and CDSCO-approved "
        "prescribing information have not yet been compared.", SMALL))
    story.append(Spacer(1, 4))
    mrows = []
    for m in meds_data:
        s_ = m["source"]
        cell = [Paragraph(f"<b>{escape(m['ingredient'])}</b> "
                          f"({escape(m['group'])})", CELL),
                Paragraph(escape(
                    f"Source: {s_['kind']}: {s_['product']}"
                    + (f" ({s_['manufacturer']})" if s_.get("manufacturer")
                       else "")
                    + f"; date: {s_.get('label_effective') or 'not captured'}"
                    + (f"; version {s_['label_version']}"
                       if s_.get("label_version") else "")
                    + (f"; label id {s_['set_id']}" if s_.get("set_id")
                       else "")), WHERE),
                Paragraph("<b>What the source says</b>", SMALL)]
        cell += bullets(m["says"])
        if m["stages"]:
            cell.append(Paragraph("<b>Stages or weeks named by the "
                                  "source</b>", SMALL))
            cell += bullets([f"{x['when']}: {x['says']}"
                             for x in m["stages"]])
        if m["contra"]:
            cell.append(Paragraph("<b>Contraindications and boxed "
                                  "warnings</b>", SMALL))
            cell += bullets(m["contra"])
        cell.append(Paragraph("<b>Limits of this record</b>", SMALL))
        cell += bullets(m["limits"], WHERE)
        cell.append(Paragraph("<b>Questions for you</b>", SMALL))
        cell += bullets(m["questions"])
        mrows.append([p(m["id"], CELL), cell, Paragraph(BOXES, SMALL), ""])
    story.append(table(mrows, [1.9 * cm, 10.9 * cm, 2.4 * cm, 2.8 * cm],
                       ["No.", "Record", "Decision", "Comments"]))

if NUT_JSON.exists():
    nut_data = json.loads(NUT_JSON.read_text(encoding="utf-8"))
    story.append(PageBreak())
    story.append(Paragraph(
        f"4B. Nutrition guidance: draft statements "
        f"({len(nut_data['guidance'])})", H2))
    story.append(p(
        "DRAFT, PENDING_CLINICAL_REVIEW. What Indian official sources say, "
        "in our own words (the Ministry of Health's 'Booklet for expecting "
        "mothers', file dated 2011, so possibly out of date, and the NCDC 2026 "
        "heat leaflet). Best reviewed by a dietitian. The app gives no "
        "portions, diet plans, nutrient numbers or health claims. No NIN "
        "data is used. Items marked 'Flag' contain a quantity or a strong "
        "claim that the app must not repeat as written.", SMALL))
    story.append(Spacer(1, 4))
    nrows = []
    for g in nut_data["guidance"]:
        cell = [Paragraph(f"<b>{escape(g['topic'])}</b>", CELL),
                Paragraph(escape(g["says"]), CELL),
                Paragraph(escape(f"Source: {g['source']}"
                                 + (f", page {g['page']}"
                                    if g["page"] != "-" else "")), WHERE)]
        if g.get("flag"):
            cell.append(Paragraph("<font color='#9A2B00'><b>Flag:</b> "
                                  + escape(g["flag"]) + "</font>", SMALL))
        nrows.append([p(g["id"], CELL), cell, Paragraph(BOXES, SMALL), ""])
    story.append(table(nrows, [1.9 * cm, 10.9 * cm, 2.4 * cm, 2.8 * cm],
                       ["No.", "Statement", "Decision", "Comments"]))
    story.append(Paragraph("What we could not find", H3))
    for t in nut_data["gaps"]:
        story.append(p("\u2022 " + t, SMALL))

story.append(PageBreak())
story.append(Paragraph("5. Sources used for the evidence notes", H2))
story.append(p("Every source is cited and linked, not copied. 'Checked' "
               "says how and when the AI assistant read it. Reuse terms "
               "decide what we may store; most of these are cite-only.",
               SMALL))
srows = []
for sid, sc in SRC.items():
    srows.append([
        p(SHORT.get(sid, sid), CELL),
        [Paragraph(escape(sc["organisation"] + ": " + sc["title"]), SMALL),
         Paragraph(escape(sc["url"]), WHERE)],
        p((sc.get("last_updated") or sc.get("published") or "no date")
          + " / " + sc["country"], SMALL),
        p(sc["licence_note"], WHERE),
        p(sc["checked_on"] + ": " + sc["checked_how"], WHERE)])
story.append(table(srows, [3.0 * cm, 5.4 * cm, 2.3 * cm, 4.0 * cm, 3.3 * cm],
                   ["Source", "Document and link", "Date / country",
                    "Reuse", "Checked"]))

story.append(p("The medicine records in section 4A also cite US FDA drug "
               "labels (public data through openFDA, each with its own "
               "label identifier and link on the record) and the Ministry "
               "of Health's 'Booklet for expecting mothers' (cited only).",
               SMALL))
story.append(PageBreak())
story.append(Paragraph("Sign-off", H2))
story.append(table(
    [[p(f, CELL), "", ""] for f in [
        "Full name", "Qualification", "Registration number (optional)",
        "Place of work (optional)", "Sections reviewed",
        "Date review finished", "Signature"]],
    [5.0 * cm, 6.5 * cm, 6.5 * cm],
    ["", "Reviewer 1", "Reviewer 2 (if any)"]))
story.append(Spacer(1, 10))
story.append(p(
    "By signing, I confirm that I reviewed the items I marked, and that the "
    "items I approved are, to the best of my knowledge, medically correct "
    "and suitable as general information for pregnant women in India. I "
    "understand the app does not replace antenatal care."))
story.append(Spacer(1, 8))
story.append(p("Thank you. Please return to garbhmitra.feedback@gmail.com "
               "(Munendra, independent developer).", SMALL))


def footer(canvas, doc):
    canvas.saveState()
    canvas.setFont("Helvetica", 8)
    canvas.setFillColor(GREY)
    canvas.drawString(1.5 * cm, 1.0 * cm,
                      f"GarbhMitra clinical review (English) - version "
                      f"{VERSION} - no patient information")
    canvas.drawRightString(A4[0] - 1.5 * cm, 1.0 * cm, f"Page {doc.page}")
    canvas.restoreState()


OUT.parent.mkdir(parents=True, exist_ok=True)
doc = SimpleDocTemplate(str(OUT), pagesize=A4, leftMargin=1.5 * cm,
                        rightMargin=1.5 * cm, topMargin=1.5 * cm,
                        bottomMargin=1.6 * cm,
                        title="GarbhMitra clinical review (English)",
                        author="Munendra")
doc.build(story, onFirstPage=footer, onLaterPages=footer)
print("wrote", OUT, "health", len(health), "foods", len(foods),
      "meals", len(meals), "bag", len(bag))
