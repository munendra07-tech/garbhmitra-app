"""Translation sheets for GarbhMitra (Telugu and Hindi).

Each language has TWO kinds of sheet (owner decision, 11 Nov 2026):

  Everyday screen text (buttons, forms, settings, sign-in ...):
      docs/translations/telugu.csv, hindi.csv
      In use. No medical sign-off needed; a native speaker may improve it.
  Medical screen text (health information, safety and emergency wording,
  medicine wording, pregnancy dates):
      docs/translations/medical_telugu.csv, medical_hindi.csv
      "Review status" stays "PENDING qualified review" until a qualified
      health professional has checked the row (then: "Reviewed: <name>,
      <date>").

Content (lib/data) is split the same way:
      content_telugu.csv / content_hindi.csv          (food names, meals,
                                                       bag items, titles)
      medical_content_telugu.csv / ..._hindi.csv      (Learn points, food
                                                       safety notes, warning
                                                       messages, week text)

Commands, run from the project folder:

  python tool/translation_sheet.py export          screen-text sheets
  python tool/translation_sheet.py import te|hi    both screen sheets ->
                                                   lib/l10n/app_<code>.arb
  python tool/translation_sheet.py content-export  content sheets
  python tool/translation_sheet.py content-import te|hi
      -> lib/data/content_<code>.g.dart and medical_content_<code>.g.dart
  python tool/translation_sheet.py tracker
      -> docs/translations/review_tracker.csv, review_summary.md and
         lib/data/translation_review.g.dart (counts the app uses)

Every sheet row has "Translation origin" (AI_TRANSLATED or
HUMAN_TRANSLATED) and "Review status": PENDING_NATIVE_REVIEW (everyday) or
PENDING_MEDICAL_REVIEW (medical) until a PERSON writes
"NATIVE_REVIEWED: <name>, <date>" or "MEDICAL_REVIEWED: <name>, <date>".
Medical rows count as reviewed only with MEDICAL_REVIEWED.

Placeholders like {name} must be kept; lines with 112 must keep 112.
Then run: flutter gen-l10n, then flutter test.
Uses only the Python standard library.
"""

import csv
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
L10N = ROOT / "lib" / "l10n"
OUT = ROOT / "docs" / "translations"
LANGS = {"te": ("telugu", "Telugu"), "hi": ("hindi", "Hindi")}

# Where a line appears, by the start of its id.
AREAS = [
    ("medicalReview", "Health note shown in Telugu and Hindi"),
    ("readings", "My readings"), ("contractions", "Contraction timer"),
    ("doctor", "Summary for my doctor"), ("report", "Report a problem"),
    ("lock", "App lock"), ("showcase", "Showcase version"),
    ("auth", "Sign-in preview"),
    ("home", "Home screen"), ("well", "Home: daily wellbeing cards"),
    ("journey", "Home: your journey"), ("care", "Home: your care"),
    ("kitchen", "Home: Indian kitchen"), ("more", "Home: learn and more"),
    ("timeline", "Pregnancy timeline"), ("food", "Food"), ("meal", "Meal ideas"),
    ("med", "Medication list and medicine reminders"),
    ("appt", "Appointments"), ("personal", "Daily reminders"),
    ("question", "Questions for my doctor"), ("warn", "Warning signs"),
    ("learn", "Learn"), ("readAloud", "Learn: read aloud"),
    ("about", "About and privacy"), ("shareApp", "About: tell a friend"),
    ("myData", "My data"), ("backup", "My data: save a copy"),
    ("plan", "Birth and emergency plan"), ("role", "Birth plan: who it is"),
    ("emergencyCard", "Emergency card"), ("work", "Working days"),
    ("ration", "My Anganwadi ration"),
    ("bag", "Hospital bag"), ("mcp", "MCP card photos"),
    ("family", "Share with family"), ("language", "Language"),
    ("common", "Used on many screens"), ("app", "App name"),
]

# Screen-text ids whose words carry health, safety or emergency meaning.
# Everything else is everyday screen text.
MEDICAL_KEYS = {
    "homeDemoNotice", "homeWarningsHint", "wellWalkBody", "journeyBody",
    "personalNotice", "aboutNotBody", "aboutEmergency", "aboutDraftStatus",
    "commonDraftNotReviewed", "timelineKindLmp", "timelineKindDue",
    "timelineEstimateNotice", "timelineFutureDate", "timelineTooLongAgo",
    "timelineProgress", "timelineWeekNotAvailable", "learnDraftNotice",
    "learnGeneralInfo", "warnGetHelp", "warnEmergencyNumber",
    "warnCannotDetect", "medReminderTitle", "medReminderBody",
    "medReminderBodyNoName", "medSafetyNotice", "medRemindersNotice",
    "medDeleteBody", "medFormNotice", "medFieldName", "medFieldNameHelp",
    "medFieldInstructions", "medFieldReason", "medFieldPrescribedBy",
    "medFieldChecked", "medAsWritten", "medReasonLine", "medPrescribedByLine",
    "medNotChecked", "medLastChecked", "medSourceShortPrescription",
    "medSourceShortDoctor", "medSourcePrescription", "medSourceDoctor",
    "medErrorInstructions", "apptIntro", "foodDraftNotice", "foodTickHelp",
    "mealDraftNotice", "bagDraftNotice", "planIntro", "familyLineWeek",
    "familyLineEmergency", "lockCallEmergency", "medicalReviewPendingNotice",
    # Readings, contraction timer, doctor summary, problem report (11 Nov 2026)
    "readingsNotice", "readingsSystolic", "readingsDiastolic",
    "readingsSugarValue", "readingsValueBp", "readingsValueSugar",
    "contractionsNotice", "doctorHeader", "doctorLineWeek", "reportEmergency",
    # Emergency card and Working days (13 Nov 2026)
    "emergencyCardNotice", "workNotice", "rationNotice", "rationSourceBody",
    "rationHot", "rationEgg", "rationMilk", "rationWeek1", "rationWeek2",
    "rationWeek3", "rationWeek4", "rationSameEveryMonth", "rationAskWorker",
    "rationMandalNote", "rationApSourceBody", "rationApMonthly", "rationApMilk",
    "rationApKitNon", "rationApKitTribal", "rationApWhen", "rationOlderNote",
    "rationTsSourceBody", "rationTsHot", "rationTsEgg",
    "rationTsMilk", "rationTsAtCentre", "rationTsCoverage", "rationTsEnrol",
}

# Review tracking (owner decision, 11 Nov 2026). Nothing is ever marked
# reviewed by this tool: only a person writes "NATIVE_REVIEWED: <name>,
# <date>" or "MEDICAL_REVIEWED: <name>, <date>" in a sheet.
AI = "AI_TRANSLATED"
PENDING_NATIVE = "PENDING_NATIVE_REVIEW"
PENDING_MEDICAL = "PENDING_MEDICAL_REVIEW"
LEGACY_PENDING = ("PENDING qualified review",)
# Short labels that Claude checked for consistency on 11 Nov 2026 (an AI
# check, NOT a human review): screen text of at most this many characters.
SHORT_LABEL_MAX = 34

HEADER = ["Id", "Where it appears", "English", "Keep these exactly",
          "Translation", "Translation origin", "Review status",
          "Translator notes"]
MEDICAL_HEADER = HEADER


def review_status(prev: str, medical: bool) -> str:
    """The status a sheet row keeps: whatever a person wrote, else pending."""
    s = (prev or "").strip()
    if not s or s in LEGACY_PENDING or s in (PENDING_NATIVE, PENDING_MEDICAL):
        return PENDING_MEDICAL if medical else PENDING_NATIVE
    return s


def is_medical(key: str) -> bool:
    return key in MEDICAL_KEYS


def area_of(key: str) -> str:
    for prefix, name in AREAS:
        if key.startswith(prefix):
            return name
    return "Other"


def keep_note(text: str) -> str:
    notes = []
    if re.search(r"\{\w+,\s*plural", text):
        notes.append("plural form: keep {count, plural, ...} and the =0/=1/"
                     "other parts; translate only the words")
    names = sorted(set(re.findall(r"\{(\w+)(?:\}|,)", text)))
    if names:
        notes.append(" ".join("{%s}" % n for n in names))
    if "\n" in text:
        notes.append("keep the line breaks")
    return "; ".join(notes)


def load_arb(path: Path) -> dict:
    if not path.exists():
        return {}
    return json.loads(path.read_text(encoding="utf-8"))


def _read_sheet(path: Path, key_col: str) -> dict:
    """Rows of an existing sheet by [key_col], so re-exports keep work."""
    rows = {}
    if path.exists():
        with path.open(encoding="utf-8-sig", newline="") as f:
            for row in csv.DictReader(f):
                rows[row.get(key_col, "") or ""] = row
    return rows


def export() -> None:
    en = load_arb(L10N / "app_en.arb")
    OUT.mkdir(parents=True, exist_ok=True)
    for code, (file_name, _) in LANGS.items():
        existing = load_arb(L10N / f"app_{code}.arb")
        ui_path = OUT / f"{file_name}.csv"
        med_path = OUT / f"medical_{file_name}.csv"
        old = {**_read_sheet(ui_path, "Id"), **_read_sheet(med_path, "Id")}
        ui_rows, med_rows = [], []
        for key, value in en.items():
            if key.startswith("@"):
                continue
            prev = old.get(key, {})
            # The sheet is the source of truth; the .arb only fills gaps.
            text = prev.get("Translation", "") or existing.get(key, "") or ""
            note = prev.get("Translator notes", "") or ""
            medical = is_medical(key)
            origin = prev.get("Translation origin", "") or AI
            status = review_status(prev.get("Review status", ""), medical)
            row = [key, area_of(key), value, keep_note(value), text, origin,
                   status, note]
            (med_rows if medical else ui_rows).append(row)
        # utf-8-sig so Excel shows Telugu and Hindi letters correctly.
        for path, header, rows in ((ui_path, HEADER, ui_rows),
                                   (med_path, MEDICAL_HEADER, med_rows)):
            with path.open("w", encoding="utf-8-sig", newline="") as f:
                w = csv.writer(f)
                w.writerow(header)
                w.writerows(rows)
            print(f"Wrote {path.relative_to(ROOT)} ({len(rows)} lines)")


def placeholders(text: str) -> set:
    return set(re.findall(r"\{(\w+)(?:\}|,)", text))


def import_lang(code: str) -> int:
    if code not in LANGS:
        print("Use: import te   or   import hi")
        return 2
    file_name, _ = LANGS[code]
    sheet = OUT / f"{file_name}.csv"
    en = load_arb(L10N / "app_en.arb")
    out = {
        "@@locale": code,
        "@@note": f"Made by tool/translation_sheet.py from docs/translations/"
                  f"{file_name}.csv and medical_{file_name}.csv. Lines not "
                  f"here show in English.",
    }
    problems = []
    all_rows = []
    for path in (sheet, OUT / f"medical_{file_name}.csv"):
        if path.exists():
            with path.open(encoding="utf-8-sig", newline="") as f:
                all_rows.extend(csv.DictReader(f))
    if all_rows:
        for row in all_rows:
            key = (row.get("Id") or "").strip()
            text = (row.get("Translation") or "").strip()
            if not key or not text:
                continue
            if key not in en:
                problems.append(f"{key}: not an id in app_en.arb (skipped)")
                continue
            if placeholders(text) != placeholders(en[key]):
                problems.append(
                    f"{key}: placeholders differ from English "
                    f"{sorted(placeholders(en[key]))} (skipped)")
                continue
            out[key] = text
    target = L10N / f"app_{code}.arb"
    target.write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n",
                      encoding="utf-8")
    print(f"Wrote {target.relative_to(ROOT)}: {len(out) - 2} translated "
          f"lines. Untranslated lines will show in English.")
    for p in problems:
        print("PROBLEM:", p)
    print("Next: flutter gen-l10n, then flutter test")
    return 1 if problems else 0


# ---------------------------------------------------------------------------
# Content (Learn topics, food names, meal ideas, notes, bag items).
# The English list comes from docs/translations/content_english.json, which
# test/content_translation_test.dart keeps up to date. Translations go into
# lib/data/content_te.g.dart / content_hi.g.dart (looked up by English text).

CONTENT_HEADER = ["Where it appears", "English", "Translation",
                  "Translation origin", "Review status", "Translator notes"]
MEDICAL_CONTENT_HEADER = CONTENT_HEADER
DATA = ROOT / "lib" / "data"
VAR = {"te": "contentTe", "hi": "contentHi"}
MEDICAL_VAR = {"te": "medicalContentTe", "hi": "medicalContentHi"}

# Content that is only a name or label (no health meaning).
NOT_HEALTH = ("Food name", "Meal idea", "Hospital bag item",
              "Learn: topic title", "Pregnancy timeline: week title")


def content_is_medical(where: str) -> bool:
    return not where.startswith(NOT_HEALTH)


def content_export() -> None:
    items = json.loads((OUT / "content_english.json").read_text(
        encoding="utf-8"))
    for code, (file_name, _) in LANGS.items():
        gen_path = OUT / f"content_{file_name}.csv"
        med_path = OUT / f"medical_content_{file_name}.csv"
        old = {**_read_sheet(gen_path, "English"),
               **_read_sheet(med_path, "English")}
        gen_rows, med_rows = [], []
        for it in items:
            prev = old.get(it["english"], {})
            tr = prev.get("Translation", "") or ""
            note = prev.get("Translator notes", "") or ""
            medical = content_is_medical(it["where"])
            origin = prev.get("Translation origin", "") or AI
            status = review_status(prev.get("Review status", ""), medical)
            row = [it["where"], it["english"], tr, origin, status, note]
            (med_rows if medical else gen_rows).append(row)
        for path, header, rows in (
                (gen_path, CONTENT_HEADER, gen_rows),
                (med_path, MEDICAL_CONTENT_HEADER, med_rows)):
            with path.open("w", encoding="utf-8-sig", newline="") as f:
                w = csv.writer(f)
                w.writerow(header)
                w.writerows(rows)
            print(f"Wrote {path.relative_to(ROOT)} ({len(rows)} lines)")


def _dart_string(s: str) -> str:
    return "'" + (s.replace("\\", "\\\\").replace("'", "\\'")
                  .replace("$", "\\$").replace("\n", "\\n")) + "'"


def _read_content_pairs(path: Path, english: set, problems: list) -> list:
    pairs = []
    if not path.exists():
        return pairs
    with path.open(encoding="utf-8-sig", newline="") as f:
        for row in csv.DictReader(f):
            en = (row.get("English") or "").strip()
            tr = (row.get("Translation") or "").strip()
            if not en or not tr:
                continue
            if en not in english:
                problems.append(f"not in current content (skipped): {en[:60]}")
                continue
            if "112" in en and "112" not in tr:
                problems.append(f"112 missing (skipped): {en[:60]}")
                continue
            pairs.append((en, tr))
    return pairs


def _write_content_dart(target: Path, var: str, sheet_name: str, code: str,
                        pairs: list, medical: bool) -> None:
    lines = [
        f"// GENERATED by tool/translation_sheet.py content-import {code}"
        f" from docs/translations/{sheet_name}. Do not edit.",
    ]
    if medical:
        lines.append("// MEDICAL content: see the Review status column in the"
                     " sheet (PENDING qualified review until signed off).")
    lines += ["", f"const Map<String, String> {var} = {{"]
    for en, tr in pairs:
        lines.append(f"  {_dart_string(en)}:")
        lines.append(f"      {_dart_string(tr)},")
    lines.append("};")
    target.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(f"Wrote {target.relative_to(ROOT)}: {len(pairs)} translations.")


def content_import(code: str) -> int:
    if code not in LANGS:
        print("Use: content-import te   or   content-import hi")
        return 2
    file_name, _ = LANGS[code]
    english = {it["english"] for it in json.loads(
        (OUT / "content_english.json").read_text(encoding="utf-8"))}
    problems = []
    general = _read_content_pairs(OUT / f"content_{file_name}.csv", english,
                                  problems)
    medical = _read_content_pairs(OUT / f"medical_content_{file_name}.csv",
                                  english, problems)
    _write_content_dart(DATA / f"content_{code}.g.dart", VAR[code],
                        f"content_{file_name}.csv", code, general, False)
    _write_content_dart(DATA / f"medical_content_{code}.g.dart",
                        MEDICAL_VAR[code], f"medical_content_{file_name}.csv",
                        code, medical, True)
    for p in problems:
        print("PROBLEM:", p)
    print("Next: flutter test")
    return 1 if problems else 0


# ---------------------------------------------------------------------------
# Review tracker: one row per English line or content item, with the Telugu
# and Hindi translation, where it came from, and its review status, all
# read from the sheets. Also writes a summary and the counts the app uses
# (lib/data/translation_review.g.dart).

TRACKER_HEADER = [
    "Id", "Part", "Category", "Where it appears", "English", "English status",
    "Telugu", "Telugu origin", "Telugu status",
    "Hindi", "Hindi origin", "Hindi status", "Notes",
]
CATEGORIES = ("SHORT_UI_LABEL", "GENERAL_TEXT", "MEDICAL")
CLAUDE_PASS = ("Claude consistency pass 11 Nov 2026 (AI check, not a human "
               "review)")
APPROVED = re.compile(r"^(NATIVE|MEDICAL)_REVIEWED: .*\S.*, .*\d.*$")


def is_reviewed(status: str, medical: bool) -> bool:
    """Only a human sign-off of the right kind counts."""
    if not APPROVED.match(status or ""):
        return False
    return status.startswith("MEDICAL_REVIEWED") if medical else True


def tracker() -> int:
    en = load_arb(L10N / "app_en.arb")
    items = json.loads((OUT / "content_english.json").read_text(
        encoding="utf-8"))
    screen, content = {}, {}
    for code, (name, _) in LANGS.items():
        screen[code] = {**_read_sheet(OUT / f"{name}.csv", "Id"),
                        **_read_sheet(OUT / f"medical_{name}.csv", "Id")}
        content[code] = {
            **_read_sheet(OUT / f"content_{name}.csv", "English"),
            **_read_sheet(OUT / f"medical_content_{name}.csv", "English")}

    rows = []
    pass_file = OUT / "claude_pass_keys.txt"
    claude_pass = {
        line.strip() for line in pass_file.read_text(encoding="utf-8")
        .splitlines() if line.strip() and not line.startswith("#")
    } if pass_file.exists() else set()

    def lang_cells(row: dict, medical: bool) -> list:
        text = (row.get("Translation") or "").strip()
        if not text:
            return ["", "", "NOT_TRANSLATED"]
        return [text, row.get("Translation origin") or AI,
                review_status(row.get("Review status", ""), medical)]

    for key, value in en.items():
        if key.startswith("@"):
            continue
        medical = is_medical(key)
        category = ("MEDICAL" if medical else
                    "SHORT_UI_LABEL" if len(value) <= SHORT_LABEL_MAX else
                    "GENERAL_TEXT")
        rows.append([
            key, "Screen text", category, area_of(key), value,
            PENDING_MEDICAL if medical else "SOURCE",
            *lang_cells(screen["te"].get(key, {}), medical),
            *lang_cells(screen["hi"].get(key, {}), medical),
            CLAUDE_PASS if key in claude_pass else "",
        ])
    for i, it in enumerate(items, 1):
        medical = content_is_medical(it["where"])
        rows.append([
            f"content-{i:03d}", "Content", "MEDICAL" if medical else
            "GENERAL_TEXT", it["where"], it["english"],
            PENDING_MEDICAL if medical else "SOURCE",
            *lang_cells(content["te"].get(it["english"], {}), medical),
            *lang_cells(content["hi"].get(it["english"], {}), medical),
            "",
        ])

    target = OUT / "review_tracker.csv"
    with target.open("w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(TRACKER_HEADER)
        w.writerows(rows)
    print(f"Wrote {target.relative_to(ROOT)} ({len(rows)} rows)")

    # Summary: remaining work by language and category.
    col = {"te": (7, 8), "hi": (10, 11)}
    lines = ["# Translation review summary",
             "",
             "Made by `python tool/translation_sheet.py tracker` from the "
             "sheets. Do not edit by hand.",
             "",
             "| Language | Category | Items | AI_TRANSLATED | "
             "PENDING_NATIVE_REVIEW | PENDING_MEDICAL_REVIEW | "
             "Reviewed by a person | Not translated |",
             "| --- | --- | --- | --- | --- | --- | --- | --- |"]
    pending_medical, pending_native = {}, {}
    for code in ("te", "hi"):
        oi, si = col[code]
        pm = pn = 0
        for cat in CATEGORIES:
            sel = [r for r in rows if r[2] == cat]
            ai = sum(1 for r in sel if r[oi] == AI)
            p_n = sum(1 for r in sel if r[si] == PENDING_NATIVE)
            p_m = sum(1 for r in sel if r[si] == PENDING_MEDICAL)
            done = sum(1 for r in sel
                       if is_reviewed(r[si], cat == "MEDICAL"))
            missing = sum(1 for r in sel if r[si] == "NOT_TRANSLATED")
            # Anything not signed off by the right kind of person is still
            # waiting, whatever was written in the sheet.
            waiting_m = sum(1 for r in sel if cat == "MEDICAL"
                            and not is_reviewed(r[si], True))
            waiting_n = sum(1 for r in sel if cat != "MEDICAL"
                            and not is_reviewed(r[si], False))
            pm += waiting_m
            pn += waiting_n
            name = LANGS[code][1]
            lines.append(f"| {name} | {cat} | {len(sel)} | {ai} | {p_n} | "
                         f"{p_m} | {done} | {missing} |")
        pending_medical[code] = pm
        pending_native[code] = pn
    en_med = sum(1 for r in rows if r[5] == PENDING_MEDICAL)
    lines += ["",
              f"English: {en_med} medical lines and items are draft clinical "
              f"content, PENDING_MEDICAL_REVIEW (clinical review sheet). "
              f"Everyday English text is the source.", ""]
    (OUT / "review_summary.md").write_text("\n".join(lines),
                                           encoding="utf-8")
    print(f"Wrote {(OUT / 'review_summary.md').relative_to(ROOT)}")

    dart = [
        "// GENERATED by tool/translation_sheet.py tracker from the "
        "translation sheets.",
        "// Do not edit. Counts of items NOT yet signed off by a person.",
        "",
        "const Map<String, int> medicalReviewPendingCount = {",
        *[f"  '{c}': {n}," for c, n in pending_medical.items()],
        "};",
        "",
        "const Map<String, int> nativeReviewPendingCount = {",
        *[f"  '{c}': {n}," for c, n in pending_native.items()],
        "};",
    ]
    (DATA / "translation_review.g.dart").write_text("\n".join(dart) + "\n",
                                                    encoding="utf-8")
    print("Wrote lib/data/translation_review.g.dart", pending_medical,
          pending_native)
    return 0


if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] == "export":
        export()
    elif len(sys.argv) >= 3 and sys.argv[1] == "import":
        sys.exit(import_lang(sys.argv[2]))
    elif len(sys.argv) >= 2 and sys.argv[1] == "content-export":
        content_export()
    elif len(sys.argv) >= 3 and sys.argv[1] == "content-import":
        sys.exit(content_import(sys.argv[2]))
    elif len(sys.argv) >= 2 and sys.argv[1] == "tracker":
        sys.exit(tracker())
    else:
        print(__doc__)
