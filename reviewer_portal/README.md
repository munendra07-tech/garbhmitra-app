# GarbhMitra Expert & Reviewer Portal: evidence system

Status: ARCHITECTURE + WORKING EXAMPLE (5 items), 12 Nov 2026.
Nothing here is approved medical content. The mobile app is not changed
and stays fully offline; this folder is not part of the app build.

## What it is for

To save the clinical reviewers' time. For each piece of health content in
the app it collects what recognised organisations say, where, when, and
whether they agree, and hands a short summary to the right professional.
People approve. The AI only extracts, compares and summarises.

## How it works

```
App content (lib/data, review tracker)        Recognised sources
        |  ids HW-, FD-, ML-, HB-             (WHO, MoHFW/NHM, ICMR-NIN,
        v                                      FIGO, NICE, NHS, CDC, FDA...)
  evidence/<id>.json  <---- sources/registry.json (one entry per document:
        |                    date, country, licence, how it was checked)
        v
  tools/evidence.py check      rules + labels + flags (no hand-typed labels)
        v
  summaries/<id>.md            one page per item, routed to a reviewer role
        v
  PERSON reviews, signs        entry added to "reviews" by a person
        v
  tools/evidence.py export     only fully CLINICALLY REVIEWED items
        v
  A person copies approved wording into the app, in a normal app release
```

Folders: `sources/` registry, `evidence/` one file per content item,
`summaries/` generated reviewer pages, `audit/audit_log.jsonl` every
action with date and actor, `export/` approved content only,
`tools/evidence.py` the checker.

## What is recorded for every claim

Source and its date, where in the source (locator), what it says in our
own words (a short quote only where the licence allows), pregnancy stage,
country it applies to, evidence quality, limitations, conflicts, reuse
permission, who verified the passage and when, and unverified leads kept
apart from evidence.

## Status labels (worked out by the tool, never typed in)

| Label | Earned when |
|---|---|
| SOURCE REFERENCED | at least one supporting passage was opened and checked |
| ALIGNED WITH WHO GUIDANCE | a checked WHO passage, with its place in the document recorded, supports the claim |
| MULTI-SOURCE VERIFIED | two or more INDEPENDENT organisations support it, each with its passage located, and no conflict is open |
| INDIA CONTEXT REVIEWED | a named, qualified person has reviewed it for India |
| CLINICALLY REVIEWED | a named, qualified person has approved it |
| EVIDENCE INSUFFICIENT | no checked supporting passage |

Text that makes no outside health claim (headings, field labels, "follow
your doctor" notices, lists of names) is marked WORDING CHECK ONLY. It
still needs a reviewer's approval before export.

"WHO VERIFIED" and "WHO APPROVED" are forbidden words; the tool fails if
they appear. "Aligned with WHO guidance" means only that our text matches
a WHO document we read. WHO has not seen or approved anything.

## Rules the tool enforces

1. Indian official guidance comes first (owner rule, 12 Nov 2026): Indian
   sources are searched and listed first. WHO and other recognised bodies
   are support, or stand alone only where nothing Indian was found, and
   that gap is flagged.
2. Conflicts are never merged or settled by counting sources. An open
   conflict blocks MULTI-SOURCE VERIFIED and goes to the reviewer.
3. Two documents from one organisation count once (duplicate evidence).
4. No evidence grade unless the source states it or a named reviewer
   gives it. Otherwise "not assessed".
5. A quote may be stored only if the source's licence allows it, and it
   must be short. Otherwise paraphrase, cite and link.
6. A review counts only with name, qualification, registration number,
   date and decision, recorded by a person. The AI cannot record one.
7. Sources past their review date or older than 5 years are flagged.
8. Export contains only items where every claim is CLINICALLY REVIEWED.
   Nothing is published automatically.

## Who gets what

Obstetrician: pregnancy care, warning signs, sleep, activity. Clinical
pharmacist: medicines. Dietitian: food list, meal ideas, food safety.
Midwife: activity, sleep, hospital bag, labour. Public-health expert:
government schemes, check-up schedules, India applicability.

## What is covered (12 Nov 2026)

161 evidence files, 167 claims: all 147 health items (HW-), the 94 foods
in 11 group files (FD-GROUP-), the 6 foods left out (LO-ALL), the 35 meal
ideas (ML-ALL) and the 14 hospital-bag items (HB-ALL). Start with
`summaries/INDEX.md`: status counts, open disagreements, weak spots and
who reviews what. `tools/build_batch.py` records which passages were read
and rebuilds the files.

Main Indian sources read: the Health Ministry's "Booklet for expecting
mothers", its Community Health Officer maternal health booklet, the PMSMA
site and the NCDC 2026 heat leaflet. Not opened (listed as leads): the
2010 MoHFW antenatal care guidelines, the MCP card, the ICMR antenatal
workflow, ICMR-NIN Dietary Guidelines 2024, NICE NG201.

## Not built yet

A web interface with reviewer log-in, automatic checks for
newer editions of a source, importing signed reviews, and the step that
writes approved wording into the app. Hosting a portal online needs a
privacy and security review first (reviewer names and registration
numbers are personal data).
