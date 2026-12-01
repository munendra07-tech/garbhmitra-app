"""GarbhMitra Expert & Reviewer Portal: evidence checker.

Run from the project folder:
    python reviewer_portal/tools/evidence.py check      # rules + labels
    python reviewer_portal/tools/evidence.py summaries  # reviewer summaries
    python reviewer_portal/tools/evidence.py export     # approved items only

This tool never touches the Flutter app (lib/, assets/, android/).
Labels are worked out from the evidence files; nobody types them in.
CLINICALLY REVIEWED and INDIA CONTEXT REVIEWED come only from review
entries written by a named, qualified person. The AI never adds those.
"""
import datetime
import json
import sys
from pathlib import Path

PORTAL = Path(__file__).resolve().parent.parent
LABELS = ["SOURCE REFERENCED", "ALIGNED WITH WHO GUIDANCE",
          "MULTI-SOURCE VERIFIED", "INDIA CONTEXT REVIEWED",
          "CLINICALLY REVIEWED", "EVIDENCE INSUFFICIENT"]
FORBIDDEN = ["WHO VERIFIED", "WHO APPROVED", "WHO-VERIFIED", "WHO-APPROVED"]
ROLES = {"obstetrician", "clinical pharmacist", "dietitian", "midwife",
         "public-health expert"}
RELATIONS = {"supports", "differs", "contradicts", "context"}
REUSE = {"cite_only", "quote_and_adapt_with_credit",
         "adapt_non_commercial_with_credit", "ask_permission"}
QUOTE_OK = {"quote_and_adapt_with_credit", "adapt_non_commercial_with_credit"}
REVIEW_TYPES = {"clinical", "india_context"}
DECISIONS = {"approve", "approve_with_changes", "reject", "needs_discussion"}
WORDING_ONLY = "WORDING CHECK ONLY (no outside health claim)"
KINDS = {"clinical_claim", "service_fact", "app_notice", "label",
         "placeholder", "list_entry"}
MAX_QUOTE_WORDS = 25
STALE_YEARS = 5


def load():
    sources = json.loads((PORTAL / "sources/registry.json")
                         .read_text(encoding="utf-8"))
    items = [json.loads(p.read_text(encoding="utf-8"))
             for p in sorted((PORTAL / "evidence").glob("*.json"))]
    return sources, items


def is_human_review(r, kind):
    """A review counts only with every field filled in by a person."""
    need = ["reviewer_name", "qualification", "registration_number",
            "date", "decision", "recorded_by"]
    if r.get("type") != kind or any(not r.get(k) for k in need):
        return False
    if "AI" in r["recorded_by"] or "Claude" in r["recorded_by"]:
        return False
    return r["decision"] in {"approve", "approve_with_changes"}


def claim_labels(item, claim, sources):
    """Labels a claim has EARNED, from the evidence on file."""
    ok = [s for s in claim["sources"]
          if s["relation"] == "supports" and s["passage_verified"]]
    open_conflict = any(c["status"].startswith("OPEN")
                        for c in claim.get("conflicts", []))
    labels = []
    if not claim.get("evidence_needed", True):
        labels.append(WORDING_ONLY)
    elif not ok:
        labels.append("EVIDENCE INSUFFICIENT")
    else:
        labels.append("SOURCE REFERENCED")
        # The two stronger labels need passages whose place in the source
        # is on record, not just a source listed against the point.
        located = [s for s in ok if s["locator"] != "not recorded"]
        if any(sources[s["source_id"]]["independence_group"] == "WHO"
               for s in located):
            labels.append("ALIGNED WITH WHO GUIDANCE")
        groups = {sources[s["source_id"]]["independence_group"]
                  for s in located}
        if len(groups) >= 2 and not open_conflict:
            labels.append("MULTI-SOURCE VERIFIED")
    reviews = [r for r in item.get("reviews", [])
               if claim["id"] in r.get("claims", [])]
    if any(is_human_review(r, "india_context") for r in reviews):
        labels.append("INDIA CONTEXT REVIEWED")
    if any(is_human_review(r, "clinical") for r in reviews):
        labels.append("CLINICALLY REVIEWED")
    return labels


def claim_flags(claim, sources, today):
    flags = []
    if any(c["status"].startswith("OPEN") for c in claim.get("conflicts", [])):
        flags.append("DISAGREEMENT BETWEEN SOURCES")
    ok = [s for s in claim["sources"] if s["passage_verified"]]
    groups = [sources[s["source_id"]]["independence_group"] for s in ok
              if s["relation"] == "supports"]
    if len(groups) > len(set(groups)):
        flags.append("DUPLICATED EVIDENCE (same organisation counted once)")
    need = claim.get("evidence_needed", True)
    india = [s for s in ok if sources[s["source_id"]]["country"] == "India"]
    if need and not india:
        flags.append("NO INDIAN OFFICIAL SOURCE ON FILE")
    elif need and not any(s["relation"] == "supports" for s in india):
        flags.append("INDIAN SOURCE ON FILE DOES NOT DIRECTLY SUPPORT THIS")
    if any(not s["passage_verified"] for s in claim["sources"]):
        flags.append("A LISTED PASSAGE IS NOT YET VERIFIED")
    if any(s["locator"] == "not recorded" for s in ok):
        flags.append("PASSAGE LOCATION NOT RECORDED (re-check)")
    for s in ok:
        src = sources[s["source_id"]]
        due = src.get("next_review_due")
        if due and due < today.isoformat():
            flags.append(f"SOURCE PAST ITS REVIEW DATE ({s['source_id']})")
        dated = src.get("last_updated") or src.get("published")
        if dated and today.year - int(dated[:4]) >= STALE_YEARS:
            flags.append(f"SOURCE OLDER THAN {STALE_YEARS} YEARS, "
                         f"CHECK FOR AN UPDATE ({s['source_id']})")
    return list(dict.fromkeys(flags))


def check(sources, items):
    errors = []

    def err(where, msg):
        errors.append(f"{where}: {msg}")

    for sid, s in sources.items():
        for k in ["organisation", "title", "url", "country",
                  "independence_group", "reuse", "licence_note",
                  "checked_on", "checked_how"]:
            if not s.get(k):
                err(sid, f"source is missing '{k}'")
        if s.get("reuse") not in REUSE:
            err(sid, "unknown reuse value")
    for it in items:
        text = json.dumps(it).upper()
        for bad in FORBIDDEN:
            if bad in text:
                err(it["id"], f"forbidden wording '{bad}'")
        if not set(it["route_to"]) <= ROLES or not it["route_to"]:
            err(it["id"], "route_to must name known reviewer roles")
        for r in it.get("reviews", []):
            if r.get("type") not in REVIEW_TYPES:
                err(it["id"], "review has an unknown type")
            if r.get("decision") not in DECISIONS:
                err(it["id"], "review has an unknown decision")
            if "AI" in str(r.get("recorded_by", "")) or \
                    "Claude" in str(r.get("recorded_by", "")):
                err(it["id"], "a review was recorded by the AI; only a "
                              "person may record a review")
        for c in it["claims"]:
            if c.get("kind", "clinical_claim") not in KINDS:
                err(c["id"], "unknown kind")
            grade = c["evidence_quality"].get("grade")
            if grade is not None and not \
                    c["evidence_quality"].get("grade_stated_by"):
                err(c["id"], "an evidence grade needs 'grade_stated_by' "
                             "(the source or a named reviewer)")
            for s in c["sources"]:
                if s["source_id"] not in sources:
                    err(c["id"], f"unknown source {s['source_id']}")
                    continue
                if s["relation"] not in RELATIONS:
                    err(c["id"], "unknown relation")
                if s["passage_verified"] and not (s.get("verified_on")
                                                  and s.get("verified_by")):
                    err(c["id"], "verified passage needs who and when")
                q = s.get("quote")
                if q:
                    if sources[s["source_id"]]["reuse"] not in QUOTE_OK:
                        err(c["id"], f"quote stored from {s['source_id']} "
                                     "but its licence is cite-only")
                    if len(q.split()) > MAX_QUOTE_WORDS:
                        err(c["id"], "quote is too long")
    return errors


def summary_md(it, sources, today):
    out = [f"# {it['id']}: evidence summary", "",
           f"**Send to:** {', '.join(it['route_to'])}  ",
           f"**Where in the app:** {it['where_in_app']}  ",
           f"**App content version:** {it['app_content_version']}", "",
           "**Text in the app now:**", "", f"> {it['app_text']}", ""]
    if it.get("entries"):
        out += ["**Entries to tick (approve / change / remove each):**", ""]
        out += [f"- [ ] {e['id']}: {e['text']}" for e in it["entries"]]
        out.append("")
    for c in it["claims"]:
        labels = claim_labels(it, c, sources)
        flags = claim_flags(c, sources, today)
        out += [f"## {c['id']}: {c['claim']}", "",
                f"**Status:** {' | '.join(labels)}  ",
                f"**Flags:** {'; '.join(flags) if flags else 'none'}  ",
                f"**Pregnancy stage:** {c['pregnancy_stage']}  ",
                f"**Country:** {c['country_applicability']}  ",
                f"**Evidence quality:** {c['evidence_quality']['note']}", ""]
        if c["sources"]:
            out += ["| Source | Says | Dated | Checked | May we reuse? |",
                    "|---|---|---|---|---|"]
            for s in c["sources"]:
                src = sources[s["source_id"]]
                dated = src.get("last_updated") or src.get("published") \
                    or "not stated"
                checked = (f"{s['verified_on']}" if s["passage_verified"]
                           else "NOT VERIFIED")
                says = f"**{s['relation'].upper()}** ({s['locator']}): " \
                       f"{s['passage_summary']}"
                if s.get("quote"):
                    says += f" Quote: \"{s['quote']}\""
                out.append(f"| [{src['organisation']}: {src['title']}]"
                           f"({src['url'].replace(' ', '%20')}) | {says} | "
                           f"{dated} | {checked} | {src['licence_note']} |")
            out.append("")
        else:
            out += ["No outside source is needed for this text." if not
                    c.get("evidence_needed", True) else "No source on file.",
                    ""]
        for c2 in c.get("conflicts", []):
            out += [f"**Conflict:** {c2['what']} {c2['status']}", ""]
        if c["limitations"]:
            out += ["**Limitations:**"] + [f"- {x}" for x in c["limitations"]]
        if c.get("leads_not_verified"):
            out += ["", "**Leads not yet verified (not evidence):**"] + \
                   [f"- {x}" for x in c["leads_not_verified"]]
        out.append("")
    out += ["## Reviewer decision (to be filled in by the reviewer)", "",
            "- [ ] Approve as written   - [ ] Approve with changes   "
            "- [ ] Reject   - [ ] Needs discussion", "",
            "Corrected wording:", "", "Name, qualification, registration "
            "number, date:", "",
            "_Prepared by an AI assistant from the sources listed. It is a "
            "reading aid, not a clinical opinion and not an approval._", ""]
    return "\n".join(out)


def index_md(items, sources, today):
    from collections import Counter
    lab, by_role, conflicts, weak = Counter(), {}, [], []
    n_claims = 0
    for it in items:
        for r in it["route_to"]:
            by_role.setdefault(r, []).append(it["id"])
        for c in it["claims"]:
            n_claims += 1
            ls = claim_labels(it, c, sources)
            lab.update(ls)
            for x in c.get("conflicts", []):
                if x["status"].startswith("OPEN"):
                    conflicts.append(f"- **{c['id']}**: {x['what']}")
            fl = claim_flags(c, sources, today)
            if "EVIDENCE INSUFFICIENT" in ls:
                weak.append(f"- **{c['id']}**: {c['claim'][:110]}")
            elif "NO INDIAN OFFICIAL SOURCE ON FILE" in fl:
                weak.append(f"- {c['id']} (no Indian source): "
                            f"{c['claim'][:100]}")
    out = ["# Evidence index", "",
           f"Generated {today.isoformat()}. {len(items)} files, {n_claims} "
           "claims. Prepared by an AI assistant; nothing here is approved.",
           "", "## Status counts (per claim)", ""]
    out += [f"- {k}: {lab.get(k, 0)}" for k in LABELS + [WORDING_ONLY]]
    out += ["", "## Open disagreements for reviewers", ""] +         (conflicts or ["none"])
    out += ["", "## Weak spots (no evidence, or no Indian source)", ""] +         (weak or ["none"])
    out += ["", "## Who reviews what", ""]
    for r in sorted(by_role):
        out += [f"### {r} ({len(by_role[r])} files)", "",
                ", ".join(by_role[r]), ""]
    return "\n".join(out)


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "check"
    today = datetime.date.today()
    sources, items = load()
    errors = check(sources, items)
    if errors:
        print("PROBLEMS FOUND:")
        for e in errors:
            print(" -", e)
        sys.exit(1)
    if cmd == "check":
        from collections import Counter
        lab = Counter(l for it in items for c in it["claims"]
                      for l in claim_labels(it, c, sources))
        for k, v in lab.items():
            print(f"{v:4}  {k}")
        print(f"OK: {len(items)} items, {len(sources)} sources, no rule broken")
    elif cmd == "summaries":
        d = PORTAL / "summaries"
        d.mkdir(exist_ok=True)
        for it in items:
            (d / f"{it['id']}.md").write_text(
                summary_md(it, sources, today), encoding="utf-8",
                newline="\n")
        (d / "INDEX.md").write_text(index_md(items, sources, today),
                                    encoding="utf-8", newline="\n")
        print(f"wrote {len(items)} summaries and INDEX.md to {d}")
    elif cmd == "export":
        ready = [it for it in items if all(
            "CLINICALLY REVIEWED" in claim_labels(it, c, sources)
            for c in it["claims"])]
        d = PORTAL / "export"
        d.mkdir(exist_ok=True)
        (d / "approved_content.json").write_text(json.dumps(
            {"generated_on": today.isoformat(),
             "note": "Only items where every claim is CLINICALLY REVIEWED. "
                     "A person copies approved wording into the app; "
                     "nothing is published automatically.",
             "items": [{"id": it["id"], "app_text": it["app_text"],
                        "reviews": it["reviews"]} for it in ready]},
            indent=2, ensure_ascii=False) + "\n", encoding="utf-8",
            newline="\n")
        print(f"{len(ready)} of {len(items)} items are clinically reviewed "
              f"and were exported")
    else:
        print(__doc__)


if __name__ == "__main__":
    main()
