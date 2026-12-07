# GarbhMitra

**A free, offline pregnancy companion for women in India.**
*Use what you have. Do what you can. Stay safe.*

> ### Project status: showcase, NOT released
> - **Not published on the Google Play Store.**
> - **Health content is DRAFT and has NOT been reviewed by a qualified doctor or dietitian.**
>   Do not use it as medical advice. GarbhMitra does not replace antenatal care.
> - In an emergency in India, call **112**.
> - Work is paused until a clinical reviewer or partner joins. If you are a doctor, dietitian,
>   midwife, public-health worker, translator or developer and would like to help, write to
>   **garbhmitra.feedback@gmail.com**.

---

## Why GarbhMitra

Many pregnancy apps assume costly food, gym memberships, fast internet and lots of free time.
GarbhMitra is designed around everyday life in India: regional foods, limited money and time,
patchy internet, different languages and levels of reading, and women who work inside or outside
the home. It records and reminds; it never prescribes.

## Screenshots

(Showcase build with clearly fake example data.)

| | | |
|---|---|---|
| <img src="docs/screenshots/01_language.png" width="230" alt="Language choice"> | <img src="docs/screenshots/02_home.png" width="230" alt="Home screen"> | <img src="docs/screenshots/03_home_care.png" width="230" alt="Your care section"> |
| <img src="docs/screenshots/04_medicines.png" width="230" alt="Medication list"> | <img src="docs/screenshots/05_doctor_summary.png" width="230" alt="Summary for my doctor"> | <img src="docs/screenshots/06_readings.png" width="230" alt="My readings"> |
| <img src="docs/screenshots/07_birth_plan.png" width="230" alt="Birth and emergency plan"> | <img src="docs/screenshots/08_warning.png" width="230" alt="Warning signs screen"> | <img src="docs/screenshots/09_home_telugu.png" width="230" alt="Home screen in Telugu"> |

## Try the showcase APK

Download `GarbhMitra-showcase.apk` from the [Releases](../../releases) page (Android only).

- It is a **demonstration build**: a banner on the home screen says so, and *My data > Fill with
  sample data* fills it with fake examples.
- Android will ask you to allow installing apps from this source. Install only if you are
  comfortable doing that.
- Everything stays on the phone. Uninstalling the app deletes its data.

## Features

**Pregnancy timeline**: week and day from the last period date or due date; simple week notes
(draft); a growing-plant picture for the journey (a picture, never a measure of the baby).

**Indian food**: 94 familiar foods in 11 groups; vegetarian, vegetarian + egg, non-vegetarian and
vegan; tick foods at home and see meal ideas you can make; sourced food-safety notes (draft).

**Your care**: medicine list recorded *exactly as prescribed* (the app never changes it);
medicine, appointment and daily reminders; reminders only on working days; questions for my
doctor; my readings (BP, sugar, weight, recorded as typed, with no "normal/high/low"); a summary
to show the doctor.

**Be ready**: birth and emergency plan; emergency card with one-tap dialling of saved numbers and
112; contraction timer; hospital bag checklist (draft); photos of the MCP card; share chosen
details with family.

**Anganwadi support**: what the Andhra Pradesh and Telangana governments say about food for
pregnant women at Anganwadi centres, in plain words with source and date; Telangana centre finder
by district, project and sector (Open Data Telangana, GODL-India).

**Learn and listen**: draft topics on staying active, sleep, antenatal check-ups and work, each
point with its sources; read-aloud with the phone's own voice.

**Languages**: English, Telugu and Hindi (Telugu and Hindi written with AI help, pending native
and medical review).

**Privacy**: no account, no login, no ads, no analytics. The release build has **no internet
permission**. All data is stored on the phone, encrypted (AES-256-GCM, key in the Android
Keystore). Optional app lock; save a copy with an optional password; delete everything from
*My data*.

## Safety rules the app follows

- Never prescribes, never suggests starting, stopping or changing a medicine or dose.
- Never says a reading is normal, high or low.
- Never suggests a hospital, doctor or schedule; the user's own clinician comes first.
- Warning-signs list is deliberately **empty** until a clinician approves it; the screen gives the
  emergency number instead.
- Every health statement is marked DRAFT and linked to its sources until a named, qualified
  reviewer approves it. Silence from organisations is never treated as approval.
- No AI is used inside the app.

## Clinical review

All health wording is collected for reviewers in
[`docs/clinical_review/`](docs/clinical_review/) (PDF and Excel, with Approve / Change / Remove for
every item) and the evidence behind each item is in [`reviewer_portal/`](reviewer_portal/)
(start at `reviewer_portal/summaries/INDEX.md`). Open disagreements between sources are listed for
the reviewer rather than hidden.

### Reviewer portal (web, full stack)

A separate web app where invited clinicians record decisions on each item, with the evidence
beside it. **[Try the demo](https://munendra07-tech.github.io/garbhmitra-app/portal-demo/)**
(placeholder data only, nothing is saved, no real reviewer or health wording is shown).

- **Frontend:** React 18, TypeScript, Vite, React Router; static files.
- **Backend:** Supabase (PostgreSQL) with row level security and database functions, so the rules
  hold even if the web page is modified: invite-only sign-in, items routed by profession,
  decisions tied to a SHA-256 hash of the exact text and impossible to edit or delete, anonymised
  reviewers, nobody can give themselves a clinical role, open source disagreements must be
  acknowledged before approving, owner-only export and an append-only audit log.
- **Tests:** 29 database tests that run as real Postgres roles (PGlite, no Docker) and 13 screen
  tests (Vitest, Testing Library).
- The portal is not connected to the app: approved wording reaches the app only through a
  human-checked export. The live portal is not set up yet; its source is in a private repository.

## Built with

Flutter (Dart), Android first. Local storage only. Main packages: shared_preferences,
flutter_local_notifications, flutter_secure_storage, cryptography, local_auth, flutter_tts,
share_plus, url_launcher, image_picker, file_picker.

## Build it yourself

You need Flutter (stable) and the Android SDK.

```powershell
flutter pub get
flutter test
flutter run
```

Showcase build:

```powershell
flutter build apk --release --dart-define=SHOWCASE=true
```

Without your own `android/key.properties` (see `android/key.properties.example`), release builds are
signed with the debug key.

## Project layout

| Folder | What it holds |
|---|---|
| `lib/screens`, `lib/widgets` | Screens and shared widgets |
| `lib/logic` | Calculations and rules (pregnancy dates, reminders, backup, encryption) |
| `lib/data` | Content (draft) and on-phone storage |
| `lib/l10n` | Screen text in English, Telugu, Hindi |
| `test/` | Automated tests, including large-text and safety-wording checks |
| `docs/` | Clinical review pack, privacy policy draft, Play listing and Data safety drafts, translations |
| `reviewer_portal/` | Evidence files and summaries for reviewers |
| `tool/` | Scripts that build icons, review files and data |

## Roadmap

1. Clinical review of all health wording by a qualified doctor and dietitian.
2. Native-speaker and medical review of Telugu and Hindi.
3. Small supervised pilot.
4. Google Play release (listing and Data safety drafts are in `docs/`).

## Credits and licences

- Some notes are reworded from UK public-sector pregnancy advice under the
  [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).
- WHO guidance is cited and reworded (CC BY-NC-SA 3.0 IGO); the app is non-commercial.
- Telangana Anganwadi centre list: Open Data Telangana, Government Open Data License - India.
- Illustrations: made for GarbhMitra; the owner confirms they may be shown publicly.
- Food names carry ICMR-NIN IFCT 2017 codes as references only; no NIN tables or nutrient values
  are included.

**Code licence:** no open-source licence, so all rights are reserved by the
author. You are welcome to read the code and try the showcase APK; please ask before reusing it.

---

Made by Munendra, an independent developer in India. Contact: garbhmitra.feedback@gmail.com
