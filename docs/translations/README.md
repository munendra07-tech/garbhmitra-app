# Translating GarbhMitra into Telugu and Hindi

GarbhMitra works fully in English, Telugu and Hindi. English is the default;
on first start the app asks which language she wants, and she can change it
any time in **My data → Language** or on the home screen's **Language · భాష ·
भाषा** card.

## Two kinds of sheet (owner decision, 11 Nov 2026)

| Sheet | What it holds | Who checks it |
| --- | --- | --- |
| `telugu.csv`, `hindi.csv` | Everyday screen text: buttons, menus, forms, settings, sign-in, messages | In use. A native speaker may improve the wording at any time. |
| `medical_telugu.csv`, `medical_hindi.csv` | Health, safety, emergency, medicine and pregnancy-date wording on screens | A qualified health professional who reads the language. |
| `content_telugu.csv`, `content_hindi.csv` | Food names, meal ideas, hospital bag items, titles | Native speaker (optional polish). |
| `medical_content_telugu.csv`, `medical_content_hindi.csv` | Learn points, food safety notes, warning messages, week text | A qualified health professional. |

All translations were first written by Claude (AI). Every sheet row has:

- **Translation origin**: `AI_TRANSLATED` (all rows today), or
  `HUMAN_TRANSLATED` when a translator rewrites the line.
- **Review status**: `PENDING_NATIVE_REVIEW` (everyday rows) or
  `PENDING_MEDICAL_REVIEW` (medical rows) until a PERSON signs it off by
  writing `NATIVE_REVIEWED: <name>, <date>` or
  `MEDICAL_REVIEWED: <name>, <date>`. Medical rows count as reviewed only
  with `MEDICAL_REVIEWED`. Never write "approved" or sign off for someone
  else.

`review_tracker.csv` (one row per English line or content item, with
Telugu and Hindi side by side) and `review_summary.md` (remaining work by
language and category) are made from the sheets by
`python tool/translation_sheet.py tracker`. Do not edit them by hand.

Everyday text is in use in the app. Health screens show a note in Telugu
and Hindi until every medical row of that language is MEDICAL_REVIEWED.

## For a reviewer of medical sheets

1. Open `medical_telugu.csv` (or `medical_hindi.csv`, or the
   `medical_content_` sheets) in Excel or Google Sheets.
2. Check each **Translation** against the **English**: same meaning, simple
   words, nothing added or left out, nothing frightening.
3. Correct the Translation if needed, then set **Review status** to
   `MEDICAL_REVIEWED: <your name>, <date>`.
4. Save as **CSV UTF-8** and send the file back.

## For a translator (everyday sheets)

Correct or rewrite the **Translation** column in simple, everyday words a
woman in a village or town would use. If you rewrite a line, set
**Translation origin** to `HUMAN_TRANSLATED`. When a row is done, set
**Review status** to `NATIVE_REVIEWED: <your name>, <date>`. Write doubts in
**Translator notes**.

## Rules for everyone

- **Keep these exactly** shows what must not change: words in curly brackets
  such as `{weeks}`, `{name}`, `{date}` (keep the brackets and the English
  word inside; you may move them within the sentence), plural forms
  `{count, plural, =1{...} other{...}}` (translate only the inner words), and
  line breaks if mentioned.
- Any line with `112` must keep `112`.
- `GarbhMitra`, `ASHA`, `ANM`, `MCP` and `PIN` stay as they are.

## For the project owner (or Claude)

Put a returned sheet in this folder with the same name, then run in the
project folder:

```
python tool/translation_sheet.py import te
python tool/translation_sheet.py content-import te
flutter gen-l10n
flutter test
```

(Use `hi` for Hindi.) `import` reads both the everyday and the medical
screen sheet and writes `lib/l10n/app_te.arb`; `content-import` writes
`lib/data/content_te.g.dart` and `medical_content_te.g.dart`. Lines whose
`{placeholders}` changed, or that lost `112`, are refused and listed as
PROBLEM.

If English lines are added or changed, refresh the sheets with
`python tool/translation_sheet.py export` (screen text) and, after
`flutter test test/content_translation_test.dart --dart-define=UPDATE_CONTENT_LIST=true`,
`python tool/translation_sheet.py content-export`. What is already in the
sheets (translations, notes, review status) is kept; the sheet wins over the
app files.

After any change to a sheet, run `python tool/translation_sheet.py tracker`
and `flutter test`. When every medical row of a language is
`MEDICAL_REVIEWED`, the app's count for that language becomes 0 and the
health-review note disappears by itself; no code change is needed.
