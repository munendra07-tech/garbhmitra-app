# Pregnancy Medicine Safety Database: sources and acquisition plan

Status: PLAN ONLY (12 Nov 2026). No medicine data has been collected, no
medicine has been judged, and nothing in the app has changed.

Researched on 12 Nov 2026 from public web pages. "Not found" means I could
not confirm it from a public page; it does not mean it does not exist.
Nothing here is a medical recommendation.

## 1. The main finding

No single organisation offers what GarbhMitra needs (Indian brands AND
trimester-level pregnancy information, with permission to put it in an app).
The database has to be built in two layers:

1. **Identity layer** (what is this medicine?): brand name, generic
   ingredients, combination, strength, form, maker. Best source: the
   government ABDM Drug Registry.
2. **Pregnancy knowledge layer** (what is known about each INGREDIENT in
   pregnancy?): written per ingredient by our own obstetrician and clinical
   pharmacist, citing sources we are allowed to cite. A brand inherits the
   notes of its ingredients.

There are far fewer ingredients than brands (the registry reports about
1.23 lakh brands but about 10,000 generics), so review effort goes on
ingredients, starting with the ones most used in pregnancy.

## 2. Source comparison matrix

| Source | What it has | Pregnancy information | Download / API | Cost (public) | Updates | May we store / redistribute? | Contact |
|---|---|---|---|---|---|---|---|
| **ABDM Drug Registry** (NHA, with CDSCO and NRCeS Pune). Launched 29 Jun 2026 | Reported: 1.23 lakh+ branded medicines, 10,000+ generics, about 29,000 substances; search by brand, generic, substance, maker; SNOMED CT coded | None reported | News reports say "open APIs". I could not confirm the portal address, API documents or onboarding steps. ABDM integrations normally start at sandbox.abdm.gov.in | Not published (ABDM sandbox is normally free) | Not published | NOT STATED. Must ask in writing | abdm.gov.in ; sandbox.abdm.gov.in ; NRCeS nrces.in |
| **IPC: National Formulary of India 2026** (7th edition, launched Sep 2026) | Generic monographs: indications, dose, contraindications, precautions, adverse effects | Yes, inside monographs (whether there is a separate pregnancy appendix: not confirmed) | Book and "NFI Online" digital version. No API found | IPC lists Rs 660 + 5% GST (digital), Rs 800 (print), Rs 1000 + 5% GST (both). Confirm with IPC | New edition every few years (2021, 2026) | Copyright IPC. Assume NO storing in an app without written permission (same situation as the NIN books) | ipc.gov.in ; publications lalit.ipc@gov.in ; comments lab.ipc@gov.in ; phone 0120-2783400 ; Sector 23, Raj Nagar, Ghaziabad 201002 |
| **CDSCO** | Lists of approved new drugs, approved fixed-dose combinations (1961 onwards), banned/unapproved combinations | None | PDF lists on cdsco.gov.in. No open-data or API found (SUGAM is for filing applications) | Free to read | Lists added through the year | Government publication; reuse terms not found. Cite and link; ask before bulk copying | cdsco.gov.in |
| **PvPI** (at IPC) | Drug safety alerts (188 issued so far, per PvPI newsletter), newsletters | Only when an alert concerns pregnancy | PDF alerts on ipc.gov.in. No process for raw data requests found | Free to read | Roughly monthly alerts | Not stated. Cite and link | pvpi.ipc@gov.in (from older documents, verify) |
| **UKTIS / BUMPS** (UK Health Security Agency service) | Evidence monographs per medicine (UKTIS) and plain-language leaflets (BUMPS) | Yes: the strongest free evidence summaries, often by stage of pregnancy | Web pages only. Summaries open; fuller monographs need free registration. No API or dataset | Free to read | Each monograph carries its own date | Copyright UKTIS, all rights reserved. Free reuse only for education inside the UK NHS. Anyone else needs written permission. UKTIS says non-UK users should also look at ENTIS (entis-org.eu) and MotherToBaby (mothertobaby.org) | uktis.org ; medicinesinpregnancy.org ; UKTIS, Regent Point, Regent Farm Road, Gosforth, Newcastle upon Tyne NE3 3HD. No permissions email found |
| **MIMS / CIMS India** (CIMS Medica India Pvt Ltd) | Indian brands, generics, strengths, forms; drug database as API or flat file; "Drug Pregnancy Alert" module | Yes, but based on the old US FDA letter grades (A, B, C, D, X) plus MIMS's own "Z" | Commercial licence only | Not published; ask for a quote | Commercial, continuous | Only under a paid licence contract | enquiry.in@cims.co.in ; +91 22 6612 2600 |
| **Eka Care** developer platform | Indian drug search (brand / composition); a "pharmacology" API whose data Eka says was extracted from the National Formulary of India by an AI vision model and checked by Eka clinicians (the linked source file is NFI 2011) | A `pregnancy_category` field described as FDA letters | API with credentials (developer.eka.care) | Not published | "Expanding" | Not stated. NFI copyright belongs to IPC, so rights are unclear. Do not treat as authoritative | ekaconnect@eka.care |
| **DrugDetail** (Hyderabad start-up, founded 2022) | A clinical decision support product for hospitals/EMRs with "evidence-based drug information" for India | Not confirmed | Not confirmed (their site did not open for me). The "by MyHealth" link could not be verified | Not published | Not published | Commercial contract only | drugdetail.in ; LinkedIn company page |

Extra source worth adding: **FOGSI** (the Indian obstetricians' federation).
Its FDMSE committee published "Gyan Vahini: Safe Drugs Use in Pregnancy &
Lactation" (Nov 2025), and FOGSI-ICOG publish Good Clinical Practice
Recommendations. Indian, written by obstetricians, and a natural partner
(fogsi.org). Reuse permission must be asked.

Two warnings for the clinical team:
- The US FDA stopped using the A/B/C/D/X letters in its own labelling in
  2015 because they oversimplify. Sources that still give only a letter
  (MIMS, Eka) should not be the basis of a record. The reviewers decide.
- Anything extracted by AI from a book (Eka's NFI data) is a pointer to
  look something up, never evidence.

## 3. Who to contact first (in this order)

1. **IPC, Ghaziabad.** Buy NFI 2026 (digital + print, about Rs 1000 + GST)
   for the reviewers. In the same email ask: (a) may a free nonprofit app
   cite NFI 2026 and store short reworded statements per ingredient;
   (b) is there a licence for the digital data; (c) how to receive PvPI
   safety alerts and whether PvPI would advise.
2. **NHA (ABDM) and NRCeS Pune.** Ask how a nonprofit app gets Drug
   Registry access, what fields exist (strength, form, combinations), the
   terms of use, and whether the data may be kept offline on the phone.
   Use the ABDM sandbox route.
3. **Find the two reviewers** (needed before any record is written): an
   obstetrician (try the local FOGSI society or a medical college) and a
   clinical pharmacist (PharmD department, or a college that is a PvPI
   ADR monitoring centre). This can be the same search as the clinical
   reviewer for the current app content.
4. **UKTIS.** Ask for written permission to cite and link their
   monographs and to store our own short summaries with credit, in a free
   nonprofit app outside the UK.
5. **FOGSI** (FDMSE committee). Ask to use their document as a reference
   and whether they would review or endorse.

Later, only if needed and funded: quotes from MIMS/CIMS, Eka Care and
DrugDetail. They cost money and their terms may not allow an offline app.

Do not contact anyone as "an approved medical app". Say plainly: free,
nonprofit, in development, content under clinical review.

## 4. Step-by-step acquisition plan

**Step 1. Decide the purpose (owner + reviewers, before any data).**
Write one page: who will see this information and what it may say. The
project rules (CLAUDE.md 4E) already forbid telling a woman to start, stop
or change a medicine, or calling a medicine safe or unsafe just because
she is pregnant. Suggested first use: a tool for the REVIEWERS and for
"questions to ask my doctor", not a verdict shown to users.

**Step 2. Send the five contacts in section 3.** Keep every reply (PDF or
screenshot) in a private folder. No permission in writing = do not store
that source's content.

**Step 3. Agree the record format** (section 5) with the two reviewers.

**Step 4. Choose the first 30 to 50 ingredients.** The obstetrician picks
the medicines most often prescribed or self-bought in pregnancy in India.
Claude does not choose them.

**Step 5. Build the identity layer** once ABDM access is granted: brand,
ingredients, strength, form, maker, registry code. Combination medicines
list every ingredient. Until then, type entries by hand from the pack.

**Step 6. Draft each ingredient record.** The clinical pharmacist fills
the record from permitted sources, with a citation and date for every
statement. Status: PENDING_CLINICAL_REVIEW.

**Step 7. Verify** (section 6). Only after both reviewers sign does a
record become APPROVED.

**Step 8. Keep it current.** Check PvPI alerts and CDSCO notices monthly;
re-review every record at least yearly or when a source changes.

**Step 9. Only then decide how the app uses it,** with a legal check
(a tool that flags medicine risks may be regulated as medical software in
India; ask a lawyer) and a small supervised pilot.

## 5. Proposed record format (nothing filled in yet)

Identity (per product): registry code, brand name, maker, form, each
ingredient with strength, combination yes/no, source and date.

Pregnancy knowledge (per ingredient):
- `review_status`: PENDING_CLINICAL_REVIEW (default) / APPROVED / WITHDRAWN
- what is known, by first, second and third trimester
- any gestational-week limits, exactly as the source states them
- contraindications and clinical exceptions (when doctors still use it)
- strength of evidence (human studies / animal only / little data)
- sources: name, edition or page date, link, date read, permission on file
- drafted by (pharmacist), reviewed by (obstetrician), dates, version
- plain-language wording for users: empty until approved; it must always
  say to follow her own doctor and never to stop a prescribed medicine

Rule in code when this is ever built: anything not APPROVED is hidden
from users, and a test enforces it (same pattern as the translation
review tracker).

## 6. Verification workflow

1. Clinical pharmacist drafts from at least two permitted sources
   (for example NFI 2026 and UKTIS), noting where they disagree.
2. Obstetrician reviews independently: Approve / Change / Reject, with
   reason.
3. Disagreement: both discuss; unresolved items stay PENDING and are
   recorded as "experts differ".
4. Both sign (name, registration number, date). Only a person can set
   APPROVED; Claude never does.
5. Plain-language wording gets its own review, then translation from the
   approved English, checked by a health professional in that language.
6. Urgent correction path: any reviewer can set WITHDRAWN at once; the
   record is hidden at the next app update.
7. Every change is kept with date and version.

## 7. What will NOT be done

- No blacklist or "unsafe medicines" list written by Claude or copied
  from a website.
- No scraping of MIMS, 1mg, UKTIS, Eka or any other site.
- No copying NFI text into the app without IPC's written permission.
- No invented API addresses; integration starts only from official
  documents received from the organisation.
- No change to the current medication list, which only records what the
  woman's own prescription says.

## 8. Open questions for the owner

- Is the first use for reviewers only, or shown to users?
- Budget: is about Rs 1,050 for NFI 2026 acceptable now?
- Who will be the obstetrician and the clinical pharmacist?

## 9. Pages used (12 Nov 2026)

- Drug Registry launch: medicaldialogues.in (30 Jun 2026),
  digitalhealthnews.com, PIB release PRID 2278991 (page blocked to me)
- NHA Drug Registry consultation paper (2022)
- IPC: ipc.gov.in NFI 2026 release page (prices, seen through search;
  the page itself returned an error), IPC supply order form 2026
- CDSCO: cdsco.gov.in FDC and new drug approval pages
- PvPI newsletter Jan to Mar 2026, PvPI drug safety alerts on ipc.gov.in
- UKTIS: medicinesinpregnancy.org terms and copyright notice; NHS SPS
  page on pregnancy medicine resources
- MIMS: corporate.mims.com, cds.mims.com, mims.com/pregdef
- Eka Care: developer.eka.care (pharmacology and medical-db pages)
- DrugDetail: inc42.com company profile
- FOGSI: fogsi.org Gyan Vahini Nov 2025, FOGSI-ICOG GCPR page

## 10. If IPC (or another publisher) says no

Researched 12 Nov 2026. Not legal advice; confirm with a lawyer before release.

- We may still BUY the book and let the reviewers READ it. Only storing
  its text or tables in the app needs permission.
- Pregnancy notes are written per ingredient by our own clinical
  pharmacist, in their own words, built from sources that allow reuse:
  - US FDA drug labels via openFDA / DailyMed: public domain, CC0
    (open.fda.gov/license). The "8.1 Pregnancy" section of US labels.
    US products, so the reviewers decide what applies in India.
  - EMA product information (SmPC section 4.6, pregnancy): EMA allows
    reproduction with the source acknowledged (EMA legal notice).
  - LactMed (US National Library of Medicine), for breastfeeding later:
    free download; follow NLM terms and keep its disclaimer.
  - Indian government documents (NLEM, MoHFW maternal health guidelines,
    CDSCO lists, PvPI alerts): cite and link; ask before bulk copying.
  - Open-access research papers with a CC BY licence.
- Cite-only sources (link and name, never copy): NFI 2026, UKTIS/BUMPS,
  FOGSI documents, TGA pregnancy database.
- Never: pirated PDFs, scraping, Eka Care's NFI-derived data, copying the
  layout or wording of the NFI.
