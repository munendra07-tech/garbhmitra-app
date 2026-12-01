"""Builds the evidence files for every content item (run after research).

    python reviewer_portal/tools/build_batch.py

Reads the app's review tracker and source list (read-only) and writes
reviewer_portal/evidence/*.json. It never writes into the app.

Order of preference for sources (owner rule, 12 Nov 2026): Indian official
guidance first; WHO and other recognised bodies only as support or where
nothing Indian was found. Disagreements are recorded, never merged.

Everything typed in this file is something the AI assistant actually read
on the date given, or is marked as not verified. Nothing here is an
approval.
"""
import csv
import json
import re
from pathlib import Path

PORTAL = Path(__file__).resolve().parent.parent
ROOT = PORTAL.parent
TODAY = "2026-11-12"
EARLIER = "2026-11-10"
AI = "AI assistant (Claude), extraction only"
AI_EARLIER = "AI assistant (Claude), earlier session, per the app's source list"
VERSION = "git f26148a (12 Nov 2026)"


def dump(path, obj):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(obj, indent=2, ensure_ascii=False) + "\n",
                    encoding="utf-8", newline="\n")


# ------------------------------------------------------------ sources
registry_path = PORTAL / "sources/registry.json"
registry = json.loads(registry_path.read_text(encoding="utf-8"))
EARLIER_HOW = ("Read by the AI assistant in an earlier session (recorded in "
               "the app's source list); not re-opened on 12 Nov 2026")
registry.update({
    "ap-go-ms-16-2019": {
        "organisation": "Government of Andhra Pradesh, Department for Women, Children, Differently Abled and Senior Citizens (Prog.I)",
        "title": "G.O.Ms.No.16 dated 26-11-2019: Implementation of Y.S.R. Sampurna Poshana (additional nutrition for children, pregnant women and lactating mothers in 77 scheduled and tribal sub plan mandals)",
        "url": "https://static.vikaspedia.in/mediastorage/document/2019WCDW_MS16.PDF",
        "published": "2019-11-26", "last_updated": None, "next_review_due": None,
        "country": "India", "type": "state government order",
        "independence_group": "AP-WDCW", "reuse": "cite_only",
        "licence_note": "A government order. No reuse statement found. Facts are restated in our own words and the order is cited. Copy hosted on vikaspedia.in; an official AP government copy should be obtained. It covers 77 listed mandals only; whether it still applies, or was extended statewide, was not confirmed.",
        "checked_on": "2026-11-13", "checked_how": "PDF downloaded and all 7 pages read by the AI assistant (Annexure I mandal list and Annexure II food model)",
    },
    "ap-wdcw-saksham-page": {
        "organisation": "Government of Andhra Pradesh, Women Development and Child Welfare Department",
        "title": "Saksham Anganwadi and Poshan 2.0 (department web page: services, norms, components, budget)",
        "url": "https://wdcw.ap.gov.in/Schemes/Saksham",
        "published": None, "last_updated": None, "next_review_due": None,
        "country": "India", "type": "state government programme page",
        "independence_group": "AP-WDCW", "reuse": "cite_only",
        "licence_note": "Official department page with no reuse statement found. Facts are restated in our own words and the page is cited. The page is NOT dated (it shows FY 2026-27 budget figures and a 2026 copyright line).",
        "checked_on": "2026-11-14", "checked_how": "Page opened in a browser; full text and its three tables read by the AI assistant",
    },
    "ts-wdcw-arogya-lakshmi": {
        "organisation": "Government of Telangana, Women Development and Child Welfare Department",
        "title": "ArogyaLaxmi programme (One Full Meal for pregnant and lactating women at the Anganwadi centre), operational page",
        "url": "https://wdcw.tg.nic.in/Arogya_Lakshmi",
        "published": None, "last_updated": None, "next_review_due": None,
        "country": "India", "type": "state government programme page",
        "independence_group": "TS-WDCW", "reuse": "cite_only",
        "licence_note": "An official department web page with no reuse statement found. Facts are restated in our own words and the page is cited. The page is NOT dated; it says the programme started 1 Jan 2013 and reached all 149 ICDS projects after 2015. It mentions iron and folic acid tablets, a medicine, which the app does not repeat.",
        "checked_on": "2026-11-13", "checked_how": "Page opened in a browser and its full text read by the AI assistant (food model table, days per month, menu)",
    },
    "mohfw-booklet-expecting-mothers": {
        "organisation": "Ministry of Health and Family Welfare, India (Maternal Health Division)",
        "title": "Booklet for expecting mothers (Safe Motherhood booklet)",
        "url": "https://medbox.org/index.php/dl/5e148832db60a2044c2d1eee",
        "published": "2011-07-11", "last_updated": None, "next_review_due": None,
        "country": "India", "type": "government booklet for pregnant women",
        "independence_group": "MoHFW-India", "reuse": "cite_only",
        "licence_note": "No reuse statement in the booklet. Cite only. Read from a third-party library copy (medbox.org); an official copy should be obtained. The date is the PDF file date (2011); no date is printed. A newer edition may exist.",
        "checked_on": TODAY, "checked_how": "PDF opened and all 24 pages read by the AI assistant",
    },
    "ncdc-heat-pregnancy-2026": {
        "organisation": "National Centre for Disease Control, Ministry of Health and Family Welfare, India",
        "title": "Ensuring Safe Pregnancy during High Temperatures with Changing Climate",
        "url": "https://ncdc.mohfw.gov.in/uploads/pdf/heat27.pdf",
        "published": "2026-03-18", "last_updated": None, "next_review_due": None,
        "country": "India", "type": "government public health advice",
        "independence_group": "MoHFW-India", "reuse": "cite_only",
        "licence_note": "No reuse statement found. Cite and link. The date is the PDF file date.",
        "checked_on": TODAY, "checked_how": "PDF opened and both pages read by the AI assistant",
    },
    "ncdc-heat-pregnancy-guidance": {
        "organisation": "National Centre for Disease Control, Ministry of Health and Family Welfare, India",
        "title": "Heat and Pregnancy: Guidance for Healthcare Professionals and Community Health Workers",
        "url": "https://ncdc.mohfw.gov.in/uploads/pdf/heat25.pdf",
        "published": None, "last_updated": None, "next_review_due": None,
        "country": "India", "type": "government guidance",
        "independence_group": "MoHFW-India", "reuse": "cite_only",
        "licence_note": "No reuse statement found (app note). Cite and link.",
        "checked_on": EARLIER, "checked_how": EARLIER_HOW,
    },
    "mohfw-mcp-card-2018": {
        "organisation": "Ministry of Health and Family Welfare, India",
        "title": "Mother and Child Protection (MCP) Card, revised 2018",
        "url": "https://hbnc-hbyc.mohfw.gov.in/assets/document/Revised India MCP Card English_(28-05-2018).pdf",
        "published": "2018-05-28", "last_updated": None, "next_review_due": None,
        "country": "India", "type": "government health card",
        "independence_group": "MoHFW-India", "reuse": "cite_only",
        "licence_note": "No reuse statement known. Cite only.",
        "checked_on": TODAY, "checked_how": "NOT OPENED: the file could not be loaded on 12 Nov 2026 (and was read only via a search summary on 10 Nov 2026)",
    },
    "who-pa-factsheet": {
        "organisation": "World Health Organization",
        "title": "Physical activity (fact sheet)",
        "url": "https://www.who.int/news-room/fact-sheets/detail/physical-activity",
        "published": None, "last_updated": "2026-11-04", "next_review_due": None,
        "country": "International", "type": "fact sheet",
        "independence_group": "WHO", "reuse": "cite_only",
        "licence_note": "WHO terms of use; no licence shown for the fact sheet. Paraphrase and cite.",
        "checked_on": TODAY, "checked_how": "Page opened and read by the AI assistant",
    },
    "nhs-exercise": {
        "organisation": "NHS (England)",
        "title": "Exercise in pregnancy",
        "url": "https://www.nhs.uk/pregnancy/keeping-well/exercise/",
        "published": None, "last_updated": "2026-09-24", "next_review_due": "2029-09-24",
        "country": "United Kingdom", "type": "public health information page",
        "independence_group": "UK-public-sector", "reuse": "quote_and_adapt_with_credit",
        "licence_note": "OGL v3.0, BUT NHS terms 3.6(b): adapted text must not be credited to the NHS.",
        "checked_on": EARLIER, "checked_how": EARLIER_HOW,
    },
    "nhs-stillbirth-prevention": {
        "organisation": "NHS (England)",
        "title": "Stillbirth: reducing the risk",
        "url": "https://www.nhs.uk/conditions/stillbirth/prevention/",
        "published": None, "last_updated": "2024-04-24", "next_review_due": "2027-04-24",
        "country": "United Kingdom", "type": "public health information page",
        "independence_group": "UK-public-sector", "reuse": "quote_and_adapt_with_credit",
        "licence_note": "OGL v3.0, BUT NHS terms 3.6(b): adapted text must not be credited to the NHS.",
        "checked_on": EARLIER, "checked_how": EARLIER_HOW,
    },
    "fda-fish-advice": {
        "organisation": "US Food and Drug Administration / Environmental Protection Agency",
        "title": "Advice about Eating Fish (revised October 2021)",
        "url": "https://www.fda.gov/food/consumers/advice-about-eating-fish",
        "published": None, "last_updated": "2021-10-01", "next_review_due": None,
        "country": "United States", "type": "government consumer advice",
        "independence_group": "US-FDA", "reuse": "cite_only",
        "licence_note": "US government page; reuse terms not checked. Cite and link. The web address was not re-opened on 12 Nov 2026.",
        "checked_on": "2026-11-09", "checked_how": "Read by the AI assistant in an earlier session (project notes, 9 Nov 2026); not re-opened on 12 Nov 2026",
    },
})
dump(registry_path, registry)

APP_SRC = {"who": "who-pa-2020", "ukcmo": "uk-cmo-pregnancy-pa",
           "nhsExercise": "nhs-exercise", "nhsSleep": "nhs-tiredness-sleep",
           "nhsStillbirth": "nhs-stillbirth-prevention",
           "whoAnc": "who-anc-2016-news", "pmsma": "mohfw-pmsma-site",
           "mcp": "mohfw-mcp-card-2018", "ncdc": "ncdc-heat-pregnancy-guidance"}
B, N = "mohfw-booklet-expecting-mothers", "ncdc-heat-pregnancy-2026"
CMO, NHS_SLEEP, WHO_FS = "uk-cmo-pregnancy-pa", "nhs-tiredness-sleep", "who-pa-factsheet"
NHS_FOOD, FDA_FISH = "nhs-foods-to-avoid", "fda-fish-advice"


def today(sid, relation, locator, summary):
    return {"source_id": sid, "relation": relation, "locator": locator,
            "passage_summary": summary, "quote": None,
            "passage_verified": True, "verified_on": TODAY,
            "verified_by": AI, "note": None}


def earlier(sid, on=EARLIER):
    return {"source_id": sid, "relation": "supports", "locator": "not recorded",
            "passage_summary": "Listed in the app as a source for this point. The exact passage was not re-checked in this pass.",
            "quote": None, "passage_verified": True, "verified_on": on,
            "verified_by": AI_EARLIER, "note": "Record where the passage is."}


def unverified(sid, why):
    return {"source_id": sid, "relation": "supports", "locator": "not recorded",
            "passage_summary": why, "quote": None, "passage_verified": False,
            "verified_on": None, "verified_by": None, "note": None}


NOT_GRADED = {"grade": None, "note": "Not assessed. No grade is recorded unless the source states one or a qualified reviewer assigns it."}
NO_GRADE_NEEDED = {"grade": None, "note": "Not applicable: this text makes no outside health claim."}

# ------------------------------------------------- read the app (read-only)
tracker = list(csv.DictReader(open(ROOT / "docs/translations/review_tracker.csv", encoding="utf-8-sig")))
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
content = [r for r in tracker if r["Part"] == "Content" and r["Category"] != "MEDICAL"]
foods = [r for r in content if r["Where it appears"].startswith("Food name")]
bag = [r for r in content if r["Where it appears"].startswith("Hospital bag item")]
meal_src = (ROOT / "lib/data/meal_ideas.dart").read_text(encoding="utf-8")
meals = [(m.group(1), ", ".join(re.findall(r"'([^']*)'", m.group(2))))
         for m in re.finditer(r"name:\s*'([^']*)',\s*needs:\s*\[([^\]]*)\]", meal_src, re.S)]

learn = (ROOT / "lib/data/learn_content.dart").read_text(encoding="utf-8")
point_sources = {}
for m in re.finditer(r"LearnPoint\(\s*((?:'(?:[^'\\]|\\.)*'\s*)+),\s*\[([^\]]*)\]", learn):
    text = "".join(re.findall(r"'((?:[^'\\]|\\.)*)'", m.group(1))).replace("\\'", "'")
    point_sources[text] = re.findall(r"'(\w+)'", m.group(2))

# ---------------------------------------------- what kind of text each is
LABELS = {10, 11, 19, 22, 28, 29, 30, 32, 33, 34, 35, 36, 38, 40, 41, 42, 43,
          53, 56, 57, 58, 59, 60, 65, 68, 70, 74, 76, 81, 83, 87, 92, 95, 98,
          101, 106, 110, 115, 121, 124, 129, 133, 136}
PLACEHOLDERS = {16, 139, 145, 147}
EMERGENCY = {4, 7, 20, 52, 64, 127, 146}
DATING = {15, 51, 63}


def route(n):
    if 22 <= n <= 44:
        return ["clinical pharmacist", "obstetrician"]
    if n in (46, 47, 48) or 140 <= n <= 144:
        return ["dietitian"] + (["obstetrician"] if n >= 140 else [])
    if n in (49, 50, 61):
        return ["midwife", "obstetrician"]
    if 65 <= n <= 75 or n in (69, 137):
        return ["obstetrician", "public-health expert"]
    if 76 <= n <= 127:
        return ["obstetrician", "midwife"]
    if 128 <= n <= 138:
        return ["obstetrician", "public-health expert"]
    if n in EMERGENCY or n == 147:
        return ["obstetrician", "public-health expert"]
    return ["obstetrician"]


# Passages the AI assistant opened and read on 12 Nov 2026 (Indian first).
READ_TODAY = {
    66: [today(B, "supports", "Page 4, Registration", "First check-up as soon as the period is missed or within the first three months."),
         today("who-anc-2016-news", "supports", "News release", "First contact within the first 12 weeks of pregnancy.")],
    71: [today(B, "supports", "Page 5, Antenatal check-up", "Haemoglobin, blood pressure, urine, weight and abdomen are checked at every visit.")],
    73: [today(B, "supports", "Page 3", "Carry the MCH card to all antenatal, postnatal and baby visits and to the place of delivery.")],
    75: [today(B, "supports", "Pages 14 and 15, Danger signals", "If any complication occurs, seek help immediately; lists signs that need the ANM, PHC or referral unit."),
         today(N, "supports", "Page 2", "If you feel unwell, do not wait; talk to the ASHA, ANM or doctor.")],
    78: [today(B, "differs", "Page 12, Rest during pregnancy", "Advises lying on the left side, saying it increases blood supply to the baby. It does not say either side is fine."),
         today(NHS_SLEEP, "supports", "Sleeping position", "Sleep on your side, either left or right.")],
    79: [today(NHS_SLEEP, "supports", "Sleeping position", "After 28 weeks, falling asleep on the back is linked to a higher risk of stillbirth; research suggests blood and oxygen flow to the baby may be the reason.")],
    80: [today(NHS_SLEEP, "supports", "Sleeping position", "If you wake on your back, do not worry; turn onto your side and go back to sleep.")],
    82: [today(NHS_SLEEP, "supports", "Sleeping position", "Pillows under the bump or between the knees may help.")],
    85: [today(B, "supports", "Page 12, Rest during pregnancy", "At least 2 hours of rest in the day; do not overexert; delegate some tasks to others.")],
    86: [today(N, "supports", "Page 2, What can mothers do", "Stay in shaded or cooler areas, keep the room cool, use fans or cold showers.")],
    88: [today(N, "context", "Page 2", "In hot weather, avoid drinks high in caffeine (says nothing about sleep).")],
    99: [today(WHO_FS, "supports", "Fact sheet, pregnancy paragraph", "Regular activity in pregnancy is linked with lower risk of pre-eclampsia, high blood pressure and diabetes in pregnancy, among other benefits.")],
    100: [today(WHO_FS, "supports", "Fact sheet, pregnancy paragraph", "States that physical activity has no adverse effect on birthweight and no increased risk of stillbirth.")],
    102: [today(B, "context", "Page 12, Rest during pregnancy", "The Indian booklet gives no activity target. It advises 8 hours of sleep, 2 hours of rest in the day, and avoiding hard work.")],
    104: [today(CMO, "supports", "Infographic text", "Muscle strengthening twice a week; examples include carrying shopping bags and yoga."),
          today(B, "differs", "Page 12, Rest during pregnancy", "Advises avoiding hard work such as lifting heavy weight.")],
    107: [today(CMO, "supports", "Infographic text", "If not active, start gradually. (The '10 minutes a day' example is not in the part read today.)")],
    111: [today(CMO, "supports", "Infographic text", "Walking is listed as a suitable activity, at home or out and about.")],
    112: [today(CMO, "supports", "Infographic text", "Dancing, cycling and swimming are listed.")],
    113: [today(CMO, "supports", "Infographic text", "Yoga is listed. (Telling the teacher is not in the part read today.)")],
    114: [today(CMO, "supports", "Infographic text", "Carrying shopping bags and climbing stairs are listed as activity."),
          today(B, "differs", "Page 12, Rest during pregnancy", "Advises avoiding hard work such as lifting heavy weight.")],
    118: [today(N, "supports", "Page 2, What can mothers do", "Drink enough water or fluids; wear light-coloured, loose cotton clothes.")],
    120: [today(CMO, "supports", "Infographic text", "Listen to your body and adapt.")],
    122: [today(N, "supports", "Page 2, What can mothers do", "Plan activities for the cooler part of the day; stay in shaded or cooler areas.")],
    123: [today(B, "supports", "Page 12, Rest during pregnancy", "Avoid hard work; do not overexert; rest in the day."),
          today(N, "supports", "Page 2, What can mothers do", "Stay hydrated by drinking enough water or fluids.")],
    125: [today(N, "supports", "Page 2", "If you feel unwell, do not wait; talk to the ASHA, ANM or doctor.")],
    126: [today(N, "supports", "Page 2, Danger signs in mothers", "Dizziness and headache are listed among heat danger signs; severe signs need immediate care (call 112)."),
          today(B, "supports", "Page 15, Danger signals", "Decreased or no movements of the baby is a sign to go to the referral unit.")],
    130: [today(B, "supports", "Page 12, Rest during pregnancy", "At least 2 hours of rest during the day.")],
    131: [today(N, "supports", "Page 2, What can mothers do", "Stay hydrated by drinking enough water or fluids.")],
    132: [today(B, "supports", "Pages 12 and 13", "Delegate some tasks to others; the family should support the pregnant woman.")],
    134: [today(B, "supports", "Page 12, Rest during pregnancy", "Avoid hard work such as lifting heavy weight; do not overexert."),
          today(N, "supports", "Page 2", "Hot weather makes the body work harder; plan activities for the cooler part of the day.")],
    135: [today(N, "supports", "Page 2, What can mothers do", "Plan activities for the cooler part of the day; stay in shaded or cooler areas.")],
    138: [today(N, "supports", "Page 2", "If you feel unwell, do not wait; rest in a cool place and talk to the ASHA, ANM or doctor.")],
    141: [today(B, "context", "Page 9, Diet during pregnancy", "Egg is named as a good source of protein for non-vegetarians. Nothing is said about how to cook it.")],
    142: [today(B, "context", "Page 9, Diet during pregnancy", "Chicken is named as a good source of protein. Nothing is said about how to cook it.")],
    143: [today(B, "context", "Pages 9 and 10", "Meat is named as a good source of protein and iron. Nothing is said about cooking or about liver.")],
    144: [today(B, "context", "Page 9, Diet during pregnancy", "Fish is named as a good source of protein. Nothing is said about mercury, raw fish or portions.")],
    147: [today(B, "context", "Pages 14 and 15, Danger signals", "An Indian official list of danger signals in pregnancy and labour exists, with where to go for each."),
          today(N, "context", "Page 2, Danger signs in mothers", "An Indian official list of heat danger signs in pregnant women exists.")],
    49: [today(B, "context", "Page 13, Family support", "Advises arranging money and transport beforehand and avoiding delay when labour starts or a complication occurs.")],
}
EMERGENCY_SRC = [today(N, "supports", "Pages 1 and 2", "Tells mothers to call 112 for immediate medical care.")]

CONFLICTS = {
    78: [{"between": [B, NHS_SLEEP],
          "what": "The Indian government booklet advises lying on the LEFT side; the UK page says either side is fine. The app says 'either side is fine'.",
          "status": "OPEN - for the reviewer. Indian official guidance has priority for the Indian context."}],
    104: [{"between": [CMO, B],
           "what": "UK guidance gives carrying shopping bags as muscle-strengthening activity; the Indian government booklet advises avoiding hard work such as lifting heavy weight.",
           "status": "OPEN - for the reviewer (how heavy is acceptable, and for whom)."}],
    114: [{"between": [CMO, B],
           "what": "UK guidance counts carrying shopping as activity; the Indian government booklet advises avoiding lifting heavy weight.",
           "status": "OPEN - for the reviewer."}],
}
EXTRA_LIMITS = {
    102: ["The Indian booklet stresses rest (8 hours at night, 2 hours in the day) and avoiding hard work, and gives no activity target. The reviewer should decide how the 150-minute advice sits with it."],
    78: ["The app sentence also says Indian heat advice suggests the left side; the 2026 NCDC leaflet read today does not mention sleeping side."],
    126: ["'Baby moving less' is supported by the Indian booklet as a danger sign in general, not specifically for hot weather."],
    72: ["Lead, not verified: ICMR Standard Treatment Workflow on antenatal care of normal pregnancy (icmr.gov.in) could not be opened on 12 Nov 2026."],
    71: ["The app says 'usually'; the Indian booklet says these are checked at every visit."],
}
LEADS = {
    72: ["ICMR Standard Treatment Workflow: antenatal management of normal pregnancy (India).",
         "MoHFW booklet page 23: ultrasonography is listed among free tests under JSSK (says nothing about timing)."],
    15: ["MoHFW 'Guidelines for Antenatal Care and Skilled Attendance at Birth by ANMs/LHVs/SNs' (2010): the copy could not be opened on 12 Nov 2026."],
    147: ["MCP card 2018 danger signs (file could not be opened on 12 Nov 2026)."],
}

# ------------------------------------------------------ health items
existing = {p.stem for p in (PORTAL / "evidence").glob("HW-*.json")}
made = []
for n, r in enumerate(health, 1):
    hid = f"HW-{n:03d}"
    text = r["English"]
    if hid in ("HW-067", "HW-069", "HW-077", "HW-102", "HW-140"):
        continue                       # hand-built examples, patched below
    app_ids = point_sources.get(text, [])
    srcs, limits, leads = [], [], list(LEADS.get(n, []))
    if n in LABELS:
        kind, claim = "label", "A heading or field label. It makes no health claim."
    elif n in PLACEHOLDERS:
        kind, claim = "placeholder", "Placeholder text. Real content has still to be written and reviewed."
    elif n in EMERGENCY:
        kind, claim = "service_fact", "112 is the emergency number to call in India; in an emergency do not wait."
        srcs = list(EMERGENCY_SRC)
        if n == 146:
            srcs.append(today(B, "supports", "Page 14", "If any complication occurs, seek help immediately."))
        limits = ["Whether 108 and 102 ambulance numbers should also be shown, and whether 112 works in every state, is for the reviewer (question Q2 in the review PDF).",
                  "The one source is a government heat leaflet, not the emergency service's own page."]
    elif n in DATING:
        kind, claim = "clinical_claim", "Pregnancy weeks are counted from the first day of the last period; the due date estimate is that date plus 280 days."
        limits = ["No source was opened for the 280-day rule in this pass. The app always labels the date as an estimate and tells the woman to follow her doctor's date."]
    elif n in (49, 97):
        kind, claim = "app_notice", "A notice about how to use this part of the app. It makes no outside health claim."
    elif app_ids or n in READ_TODAY:
        kind, claim = "clinical_claim", text
    else:
        kind, claim = "app_notice", "A notice about what the app does or does not do, or an instruction to follow the woman's own doctor. It makes no outside health claim."
    done_today = {s["source_id"] for s in READ_TODAY.get(n, [])}
    srcs += READ_TODAY.get(n, [])
    for a in app_ids:
        sid = APP_SRC[a]
        if sid in done_today:
            continue
        if sid == "mohfw-mcp-card-2018":
            srcs.append(unverified(sid, "Listed in the app, but the card was read only through a search summary and could not be opened on 12 Nov 2026."))
        elif sid == "who-pa-2020":
            srcs.append(unverified(sid, "Listed in the app as read on 10 Nov 2026. The guideline PDF was not re-opened, so the passage is not confirmed."))
        else:
            srcs.append(earlier(sid))
    # Indian sources first, then WHO, then the rest
    order = {"India": 0, "International": 1}
    srcs.sort(key=lambda s: order.get(registry[s["source_id"]]["country"], 2))
    limits += EXTRA_LIMITS.get(n, [])
    need = kind in ("clinical_claim", "service_fact")
    if need and not any(registry[s["source_id"]]["country"] == "India" and s["passage_verified"] for s in srcs):
        limits.append("No Indian official source was found for this point in this pass; the support comes from WHO or other countries.")
    if kind == "placeholder" and n == 147:
        limits.append("The warning-signs list is deliberately empty. The Indian official lists above are for the reviewer to draw on; the AI has not drafted a list.")
    item = {
        "id": hid, "content_type": "health_wording",
        "where_in_app": r["Where it appears"], "app_text": text,
        "route_to": route(n), "app_content_version": VERSION,
        "claims": [{
            "id": f"{hid}.a", "kind": kind, "evidence_needed": need,
            "claim": claim,
            "pregnancy_stage": "See the text" if need else "Not applicable",
            "country_applicability": "India (app audience)" if need else "Not applicable",
            "evidence_quality": NOT_GRADED if need else NO_GRADE_NEEDED,
            "sources": srcs, "conflicts": CONFLICTS.get(n, []),
            "limitations": limits, "leads_not_verified": leads,
        }],
        "reviews": [],
    }
    dump(PORTAL / "evidence" / f"{hid}.json", item)
    made.append(hid)

# ---------------------------------------- patch the 5 hand-built examples
def patch(hid, fn):
    p = PORTAL / "evidence" / f"{hid}.json"
    it = json.loads(p.read_text(encoding="utf-8"))
    for c in it["claims"]:
        c.setdefault("kind", "service_fact" if hid == "HW-069" else "clinical_claim")
        c.setdefault("evidence_needed", True)
    fn(it)
    for c in it["claims"]:
        seen, out = set(), []
        for s in c["sources"]:
            key = (s["source_id"], s["locator"])
            if key not in seen:
                seen.add(key)
                out.append(s)
        order = {"India": 0, "International": 1}
        c["sources"] = sorted(out, key=lambda s: order.get(registry[s["source_id"]]["country"], 2))
    dump(p, it)


def p067(it):
    c = it["claims"][0]
    c["sources"].append(today(B, "differs", "Page 4, Registration", "Says four antenatal check-ups are essential: in the first 3 months, 4th to 6th month, 7th to 8th month and 9th month."))
    if B not in c["conflicts"][0]["between"]:
        c["conflicts"][0]["between"].append(B)
    c["conflicts"][0]["what"] = "WHO advises at least 8 contacts; two Indian government documents (the booklet for mothers and the health-centre staff booklet) ask for 4 antenatal check-ups."


def p077(it):
    c = it["claims"][0]
    c["sources"].append(today(B, "context", "Page 12, Rest during pregnancy", "Advises lying on the left side because it increases blood supply to the baby. It gives no week and does not mention lying on the back."))
    c["country_applicability"] = "UK advice verified; an Indian government booklet advises the left side in general. No WHO statement was found."
    c["limitations"] = [x for x in c["limitations"] if "No Indian" not in x] + ["The Indian booklet supports side-lying (left) but not the '28 weeks' or 'not on your back' parts."]


def p102(it):
    c = it["claims"][0]
    c["sources"] += READ_TODAY[102]
    c["limitations"] += [x for x in EXTRA_LIMITS[102] if x not in c["limitations"]]


def p140(it):
    it["claims"][0]["sources"].append(today(B, "context", "Page 9, Diet during pregnancy", "Recommends milk and dairy foods such as curd, buttermilk and paneer. Nothing is said about raw, boiled or pasteurised milk."))


patch("HW-067", p067)
patch("HW-069", lambda it: None)
patch("HW-077", p077)
patch("HW-102", p102)
patch("HW-140", p140)

# -------------------------------- food safety notes 141-144: app sources
for n, extra in {141: [earlier(NHS_FOOD, "2026-11-09")], 142: [earlier(NHS_FOOD, "2026-11-09")],
                 143: [earlier(NHS_FOOD, "2026-11-09")],
                 144: [earlier(NHS_FOOD, "2026-11-09"), earlier(FDA_FISH, "2026-11-09")]}.items():
    p = PORTAL / "evidence" / f"HW-{n:03d}.json"
    it = json.loads(p.read_text(encoding="utf-8"))
    c = it["claims"][0]
    c["kind"], c["evidence_needed"], c["claim"] = "clinical_claim", True, it["app_text"]
    c["evidence_quality"] = NOT_GRADED
    c["pregnancy_stage"], c["country_applicability"] = "Whole pregnancy", "UK (and US for fish) advice; the Indian booklet names the food but gives no safety advice."
    c["sources"] += extra
    c["limitations"] = ["No Indian official food-safety advice for pregnancy was found for this point; the Indian booklet only names the food as nutritious.",
                        "ICMR-NIN Dietary Guidelines for Indians 2024 may cover this, but it could not be opened and may only be cited, not copied."]
    dump(p, it)


# ------------------------ Anganwadi ration (AP order), items numbered last
AP_FACTS = {
    "rationApSourceBody": "The AP WDCW Saksham Anganwadi and Poshan 2.0 page lists a monthly take-home ration (THR) for pregnant women and lactating mothers.",
    "rationApMonthly": "Components table, pregnant women / lactating mothers (THR monthly): rice 3 kg, dhal 1 kg, oil 500 ml, eggs 25.",
    "rationApMilk": "Components table: milk 5 litres (listed under the state budget columns for both non-tribal and tribal areas).",
    "rationApKitNon": "Components table, SNP non-tribal areas, nutrition kit: rice flakes 1 kg, ragi flour 2 kg, jaggery 250 g, groundnut chikki 250 g, dry dates 250 g.",
    "rationApKitTribal": "Components table, SNP tribal areas, nutrition kit: multigrain atta 2 kg, ragi flour 1 kg, jaggery 500 g, groundnut chikki 500 g, dry dates 500 g.",
    "rationApWhen": "Services: THR distributed twice a month, preferably on the 1st and 3rd Friday; supplementary nutrition for a minimum of 300 days a year, on average 25 days a month.",
}
TS_FACTS = {
    "rationTsSourceBody": "The Telangana WDCW Department ArogyaLaxmi page describes One Full Meal for pregnant and lactating women at the Anganwadi centre.",
    "rationTsHot": "Food model (per beneficiary per day): rice 150 g, dal (red gram) 30 g, oil 16 g, vegetables 50 g, condiments; One Full Meal is served 25 days as spot feeding at the centre.",
    "rationTsEgg": "Food model: 1 egg (50 g) a day; 30 eggs a month, of which 25 are served during spot feeding at the centre (eggs Monday to Saturday).",
    "rationTsMilk": "Food model: 200 ml milk a day; milk is served 25 days and on another 5 days as curd with rice and dal (the page also says '30 days' in its overview, an internal inconsistency).",
    "rationTsAtCentre": "Committee duties: ensure no beneficiary carries the meal home or lets another family member eat it; the page says the earlier take-home ration was too meagre and shared by the family.",
    "rationTsCoverage": "After state bifurcation (2015) the programme was scaled up to all 149 ICDS projects (31,897 main and 4,076 mini Anganwadi centres).",
    "rationTsEnrol": "Implementation: Anganwadi workers and ASHAs identify and enrol pregnant and lactating women at the centre; all get MCP cards at Village Health and Nutrition Day.",
}
RATION_FACTS = {
    "rationSourceBody": "The order is G.O.Ms.No.16 dated 26-11-2019 (Y.S.R. Sampurna Poshana); Annexure II lists the approved food; it covers the 77 mandals listed in Annexure I.",
    "rationHot": "Annexure II, pregnant women and lactating mothers (25 days a month): a daily hot cooked meal with rice 125 g, dal 30 g, oil 16 g, vegetables 50 g and condiments.",
    "rationEgg": "Annexure II, pregnant women and lactating mothers: 1 egg daily for 25 days.",
    "rationMilk": "Annexure II, pregnant women and lactating mothers: 200 ml milk daily for 25 days.",
    "rationWeek1": "Annexure II: weekly take-home ration, 1st week multigrain atta or wheat flour (2 kg).",
    "rationWeek2": "Annexure II: weekly take-home ration, 2nd week groundnut chikki (500 g).",
    "rationWeek3": "Annexure II: weekly take-home ration, 3rd week ragi flour or wheat flour (500 g) and jaggery (500 g).",
    "rationWeek4": "Annexure II: weekly take-home ration, 4th week til laddu (500 g).",
}
for n, r in enumerate(health, 1):
    if not r["Id"].startswith("ration"):
        continue
    p = PORTAL / "evidence" / f"HW-{n:03d}.json"
    it = json.loads(p.read_text(encoding="utf-8"))
    c = it["claims"][0]
    it["route_to"] = ["public-health expert", "dietitian"]
    if r["Id"] in AP_FACTS:
        c["kind"], c["evidence_needed"] = "service_fact", True
        c["claim"] = AP_FACTS[r["Id"]]
        c["pregnancy_stage"] = "Whole pregnancy and breastfeeding (6 months)"
        c["country_applicability"] = "Andhra Pradesh only; the page is undated."
        c["evidence_quality"] = {"grade": None, "note": "Not applicable: this describes a government service, not a clinical recommendation."}
        c["sources"] = [{"source_id": "ap-wdcw-saksham-page", "relation": "supports",
                         "locator": "Services and Components tables",
                         "passage_summary": AP_FACTS[r["Id"]], "quote": None,
                         "passage_verified": True, "verified_on": "2026-11-14",
                         "verified_by": AI, "note": None}]
        c["conflicts"] = []
        c["limitations"] = [
            "One official web page; it is the only source for this point.",
            "The page has no date or G.O. number, so it is not known when the quantities were set.",
            "It conflicts with the 2019 order (a hot meal at the centre) that the app also shows folded away; which applies in a given area was NOT confirmed.",
            "Milk is shown in the state-budget columns; whether it is included in every kit was not checked.",
        ]
        c["leads_not_verified"] = ["The AP G.O. behind the current monthly ration: not found."]
    elif r["Id"] in TS_FACTS:
        c["kind"], c["evidence_needed"] = "service_fact", True
        c["claim"] = TS_FACTS[r["Id"]]
        c["pregnancy_stage"] = "Whole pregnancy and breastfeeding"
        c["country_applicability"] = "Telangana only; the page is undated."
        c["evidence_quality"] = {"grade": None, "note": "Not applicable: this describes a government service, not a clinical recommendation."}
        c["sources"] = [{"source_id": "ts-wdcw-arogya-lakshmi", "relation": "supports",
                         "locator": "Food model table, menu and implementation paragraphs",
                         "passage_summary": TS_FACTS[r["Id"]], "quote": None,
                         "passage_verified": True, "verified_on": "2026-11-13",
                         "verified_by": AI, "note": None}]
        c["conflicts"] = []
        c["limitations"] = [
            "One official web page; it is the only source for this point.",
            "The page has no date or G.O. number, so it is not known whether the food model is still current.",
            "The page contradicts itself on milk (25 days with curd on 5 days, but '30 days' in the overview).",
            "The page also names iron and folic acid tablets. That is a medicine, so the app does not repeat it.",
        ]
        c["leads_not_verified"] = ["Current Telangana WDCW operational guidelines or G.O. for Arogya Lakshmi (2025-26): not found."]
    elif r["Id"] in RATION_FACTS:
        c["kind"], c["evidence_needed"] = "service_fact", True
        c["claim"] = RATION_FACTS[r["Id"]]
        c["pregnancy_stage"] = "Whole pregnancy and breastfeeding"
        c["country_applicability"] = "Andhra Pradesh only, and only the 77 mandals listed in the order, as of 2019."
        c["evidence_quality"] = {"grade": None, "note": "Not applicable: this describes a government service, not a clinical recommendation."}
        c["sources"] = [{"source_id": "ap-go-ms-16-2019", "relation": "supports",
                         "locator": "Annexure II, item 3 (pregnant women, lactating mothers)" if r["Id"] != "rationSourceBody" else "Paragraphs 3-4 and Annexures I and II",
                         "passage_summary": RATION_FACTS[r["Id"]], "quote": None,
                         "passage_verified": True, "verified_on": "2026-11-13",
                         "verified_by": AI, "note": None}]
        c["conflicts"] = []
        c["limitations"] = [
            "One state government order from 2019; it is the only source for this point.",
            "The order covers 77 listed scheduled and tribal mandals. Whether it still applies, was extended to other areas, or was changed after 2019 was NOT confirmed (later news reports describe a different or wider scheme).",
            "District names in the order are the pre-2022 names.",
            "The copy read was hosted on vikaspedia.in, not on an Andhra Pradesh government site. The reviewer or the department should confirm the current food model.",
        ]
        c["leads_not_verified"] = ["Current Andhra Pradesh WD&CW food model for pregnant and lactating women (2025-26): not found.",
                                   "Saksham Anganwadi and Poshan 2.0 national guidelines (Take Home Ration norms): listed, not read."]
    else:
        c["limitations"] = ["Wording about what the app is and is not. The reviewer should confirm it is clear and does not overpromise."]
    dump(p, it)

# ------------------------------------------------------------ food list
GROUPS = {"grains": "Grains and millets", "pulses": "Pulses and dals",
          "greens": "Green leafy vegetables", "vegetables": "Other vegetables",
          "fruits": "Fruits", "nutsSeeds": "Nuts and seeds",
          "dairy": "Milk and milk foods", "eggs": "Eggs", "chicken": "Chicken",
          "fish": "Fish and seafood", "meat": "Mutton and other meat"}
BOOKLET_FOOD = {
    "grains": "Cereals and whole grains are named as part of the diet in pregnancy.",
    "pulses": "Pulses (dal) are named as a source of protein.",
    "greens": "Green leafy vegetables are named as a rich source of iron and folic acid.",
    "vegetables": "Fresh, seasonal, locally grown vegetables are advised.",
    "fruits": "Fresh, seasonal fruits are advised.",
    "nutsSeeds": "Nuts and seeds are named as sources of protein, iron and calcium.",
    "dairy": "Milk, curd, buttermilk and paneer are named as sources of calcium and protein.",
    "eggs": "Egg is named as a source of protein for non-vegetarians.",
    "chicken": "Chicken is named as a source of protein for non-vegetarians.",
    "fish": "Fish is named as a source of protein for non-vegetarians.",
    "meat": "Meat is named as a source of protein and iron for non-vegetarians.",
}
by_group = {}
for n, f in enumerate(foods, 1):
    g = f["Where it appears"].split("(")[-1].rstrip(")")
    by_group.setdefault(g, []).append({"id": f"FD-{n:03d}", "text": f["English"]})
for g, entries in by_group.items():
    fid = f"FD-GROUP-{g}"
    dump(PORTAL / "evidence" / f"{fid}.json", {
        "id": fid, "content_type": "food_list",
        "where_in_app": f"Food list: {GROUPS.get(g, g)}",
        "app_text": f"{len(entries)} foods listed by name only ({entries[0]['id']} to {entries[-1]['id']}). The app gives no portions, nutrients or health claims.",
        "route_to": ["dietitian"], "app_content_version": VERSION,
        "entries": entries,
        "claims": [{
            "id": f"{fid}.a", "kind": "list_entry", "evidence_needed": False,
            "claim": "These foods are suitable to LIST as everyday foods for pregnant women in India (a list, not a recommendation).",
            "pregnancy_stage": "Whole pregnancy", "country_applicability": "India",
            "evidence_quality": NO_GRADE_NEEDED,
            "sources": [today(B, "context", "Pages 9 and 10, Diet during pregnancy", BOOKLET_FOOD.get(g, "Food group named in the booklet."))],
            "conflicts": [],
            "limitations": ["The booklet names food groups, not each food. Each food on the list still needs the dietitian's yes or no.",
                            "Regional suitability, allergies and medical diets are not covered.",
                            "Food names and IFCT 2017 codes are references only; no NIN data is stored (permission not received)."],
            "leads_not_verified": ["ICMR-NIN Dietary Guidelines for Indians 2024, Guideline 2 (pregnancy): cite only; could not be opened."],
        }],
        "reviews": [],
    })
    made.append(fid)

LEFT = [
    ("LO-001", "Liver is not listed.", [earlier(NHS_FOOD, "2026-11-09")], "UK advice (very high vitamin A). The Indian booklet names meat as nutritious and does not mention liver."),
    ("LO-002", "Shark, swordfish, marlin and king mackerel are not listed.", [earlier(FDA_FISH, "2026-11-09")], "US FDA advice (high mercury). No Indian source found."),
    ("LO-003", "Tuna is not listed.", [], "Left for the dietitian. No source on file."),
    ("LO-004", "Raw or undercooked meat, fish and eggs are not listed.", [earlier(NHS_FOOD, "2026-11-09")], "UK advice. No Indian source found."),
    ("LO-005", "Raw papaya and pineapple are not listed.", [], "Left for the dietitian. No source was opened; common belief in India, evidence not checked."),
    ("LO-006", "Beef and pork are not listed.", [], "The developer's decision, not a health claim."),
]
dump(PORTAL / "evidence" / "LO-ALL.json", {
    "id": "LO-ALL", "content_type": "food_list",
    "where_in_app": "Food list: foods left out on purpose",
    "app_text": "Six foods or groups are deliberately not on the food list.",
    "route_to": ["dietitian", "obstetrician"], "app_content_version": VERSION,
    "claims": [{
        "id": lid, "kind": "clinical_claim" if lid != "LO-006" else "app_notice",
        "evidence_needed": lid != "LO-006", "claim": text,
        "pregnancy_stage": "Whole pregnancy", "country_applicability": "India",
        "evidence_quality": NOT_GRADED if lid != "LO-006" else NO_GRADE_NEEDED,
        "sources": srcs, "conflicts": [], "limitations": [why],
        "leads_not_verified": [],
    } for lid, text, srcs, why in LEFT],
    "reviews": [],
})
made.append("LO-ALL")

dump(PORTAL / "evidence" / "ML-ALL.json", {
    "id": "ML-ALL", "content_type": "meal_ideas",
    "where_in_app": "Meal ideas from foods at home",
    "app_text": f"{len(meals)} everyday meal ideas, shown by name with the listed foods each one uses. No portions, no diet plan, no health claims.",
    "route_to": ["dietitian"], "app_content_version": VERSION,
    "entries": [{"id": f"ML-{n:03d}", "text": f"{name} (uses: {needs})"} for n, (name, needs) in enumerate(meals, 1)],
    "claims": [{
        "id": "ML-ALL.a", "kind": "list_entry", "evidence_needed": False,
        "claim": "These are ordinary Indian dishes made only from foods on the app's food list; they are ideas, not advice.",
        "pregnancy_stage": "Whole pregnancy", "country_applicability": "India",
        "evidence_quality": NO_GRADE_NEEDED, "sources": [], "conflicts": [],
        "limitations": ["Written by the AI assistant from common knowledge of Indian cooking; no source.",
                        "Cooking safety (well-cooked eggs, meat, fish) depends on the food-safety notes HW-140 to HW-144.",
                        "Not suitable as-is for women on a medical diet; the app says to follow the doctor or dietitian."],
        "leads_not_verified": [],
    }],
    "reviews": [],
})
made.append("ML-ALL")

dump(PORTAL / "evidence" / "HB-ALL.json", {
    "id": "HB-ALL", "content_type": "hospital_bag",
    "where_in_app": "Hospital bag: suggested items",
    "app_text": f"{len(bag)} suggested items for the hospital bag, for the mother and the baby.",
    "route_to": ["midwife", "obstetrician"], "app_content_version": VERSION,
    "entries": [{"id": f"HB-{n:03d}", "text": b["English"]} for n, b in enumerate(bag, 1)],
    "claims": [{
        "id": "HB-ALL.a", "kind": "list_entry", "evidence_needed": False,
        "claim": "These items are sensible to suggest for a hospital birth in India.",
        "pregnancy_stage": "Late pregnancy and birth", "country_applicability": "India",
        "evidence_quality": NO_GRADE_NEEDED,
        "sources": [today(B, "context", "Pages 3 and 13", "Carry the MCH card to the place of delivery; arrange money and transport beforehand. The booklet has no bag list."),
                    today(B, "context", "Page 23, JSSK", "In government hospitals delivery, medicines, tests, food during the stay and transport are free under JSSK.")],
        "conflicts": [],
        "limitations": ["The list was drafted by the AI assistant; no Indian official bag list was found.",
                        "Hospitals differ in what they provide; the app tells women to follow their hospital."],
        "leads_not_verified": [],
    }],
    "reviews": [],
})
made.append("HB-ALL")

LOG = PORTAL / "audit/audit_log.jsonl"
FIRST_RUN = '"build_batch"' not in LOG.read_text(encoding="utf-8")
if not FIRST_RUN:
    with open(LOG, "a", encoding="utf-8", newline=chr(10)) as f:
        f.write(json.dumps({"date": TODAY, "actor": AI, "action": "rebuild_batch", "target": f"{len(made)} evidence files",
                            "detail": "Files regenerated from the same recorded passages after a correction to the tools. No approval given."}) + chr(10))
with open(PORTAL / "audit/audit_log.jsonl", "a" if FIRST_RUN else "r", encoding="utf-8", newline="\n") as f:
  if FIRST_RUN:
    f.write(json.dumps({"date": TODAY, "actor": AI, "action": "add_sources", "target": "sources/registry.json",
                        "detail": "Added Indian government sources (MoHFW booklet for expecting mothers, NCDC heat leaflet 2026) and the app's earlier sources"}) + "\n")
    f.write(json.dumps({"date": TODAY, "actor": AI, "action": "build_batch", "target": f"{len(made)} evidence files",
                        "detail": "All remaining content items. Indian official sources placed first. Extraction and comparison only. No approval given."}) + "\n")
    f.write(json.dumps({"date": TODAY, "actor": AI, "action": "update_examples", "target": "HW-067, HW-077, HW-102, HW-140",
                        "detail": "Added the Indian booklet passages read on 12 Nov 2026"}) + "\n")
print("built", len(made), "files; sources", len(registry))
