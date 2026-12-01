# GarbhMitra: Google Play store listing (DRAFT)

Written by Claude (AI) on 1 Dec 2026 from the current code (commit after `1b65989`).
NOT submitted anywhere. The owner edits and approves every line before it goes into Play Console.

**Do not use this listing until:** the clinical review is done and applied, the privacy policy is
published on a web page, and the screenshots come from a normal (non-showcase) release build.
Check Google Play's current Metadata, Health apps and Data safety policies on the day of upload:
they change often.

---

## 1. Basic details

| Field | Draft | Limit |
|---|---|---|
| App name | **GarbhMitra** | 30 characters |
| App name (alternative) | GarbhMitra: Pregnancy Diary | 30 characters |
| Default language | English (India), en-IN | |
| App or game | App | |
| Free or paid | Free (cannot be changed to paid later) | |
| Category | Health & Fitness (alternative: Parenting). Avoid "Medical": the app gives no diagnosis or treatment. | |
| Tags | Choose in Play Console from its own list (pregnancy, women's health) | up to 5 |
| Contact email | garbhmitra.feedback@gmail.com | required |
| Website | https://garbhmitra-portal.vercel.app | optional |
| Privacy policy URL | [TO FILL: web page with the final privacy policy] | required |

Recommendation: use plain **GarbhMitra** as the name. Play's metadata policy dislikes extra keywords
in the title, and the short description already says what the app does.

## 2. Short description (max 80 characters)

Pick one:

- A: `Pregnancy companion for Indian women: dates, food, reminders. Works offline.`
- B: `Your pregnancy diary: week by week, Indian foods, reminders. No login needed.`

## 3. Full description (max 4000 characters)

```
GarbhMitra is a free pregnancy companion made for women in India. It works without internet, needs no account, and keeps your information on your own phone.

GarbhMitra does not replace your doctor, ANM, ASHA or antenatal check-ups. Always follow the advice of the people caring for you. In an emergency, call 112.

YOUR PREGNANCY, WEEK BY WEEK
• Enter your last period date or your due date and see your pregnancy week.
• Read simple notes about each stage, written in plain language.
• A growing-plant picture shows your journey (it is a picture, not a measurement of your baby).

INDIAN FOOD, YOUR WAY
• Familiar Indian foods in 11 groups: grains, pulses, greens, vegetables, fruits, milk, eggs, fish, chicken and more.
• Choose vegetarian, vegetarian with egg, non-vegetarian or vegan.
• Tick the foods you have at home and see simple meal ideas you can make with them.
• Food-safety notes for pregnancy, with their sources.

YOUR CARE IN ONE PLACE
• Medicine list: write your medicines exactly as your doctor prescribed them. GarbhMitra never changes them.
• Medicine, appointment and daily reminders (water, a short break, a short walk or your own words).
• Working days: reminders only on the days you work.
• Questions for my doctor: write them down so you don't forget at the check-up.
• My readings: note blood pressure, sugar or weight exactly as measured, to show your doctor.
• Summary for my doctor: a clear page you can show or share.

BE READY
• Birth and emergency plan: your hospital, transport, companion and important numbers.
• Emergency card with one-tap calling of the numbers you saved.
• Contraction timer.
• Hospital bag checklist.
• Keep photos of your Mother and Child Protection (MCP) card.
• Share chosen details with your family.

ANGANWADI SUPPORT
• What the Andhra Pradesh and Telangana governments say about food for pregnant women at Anganwadi centres, in simple words, with the source and date.
• Telangana: find your Anganwadi centre by district, project and sector (from Open Data Telangana, GODL-India).

LEARN AND LISTEN
• Short topics on staying active, sleep and rest, antenatal check-ups, and pregnancy and work, each with its sources.
• Listen button: the phone reads the text aloud.
• English, తెలుగు (Telugu) and हिन्दी (Hindi).

YOUR PRIVACY
• No login, no account, no ads.
• Everything is stored on your phone, encrypted.
• Optional app lock with your phone's screen lock or fingerprint.
• Save a copy (with an optional password) and restore it on a new phone.
• See everything saved, or delete it all, from "My data".

Found something wrong or hard to understand? Use "Report a problem" in the app or write to garbhmitra.feedback@gmail.com.

Use what you have. Do what you can. Stay safe.
```

Before submitting, check every line is still true for the release build. In particular:
- "short topics ... each with its sources" and the week notes: only after the clinical review is applied.
- Remove any feature that is turned off or removed before release.
- Do NOT add: "safe", "secure", "expert advice", "doctor approved", "trusted", "best", "No. 1",
  ratings, user testimonials, government or WHO endorsement, or prices. None of these are true or allowed.

## 4. Graphics needed

| Asset | Size | Status |
|---|---|---|
| App icon | 512 x 512 PNG, 32-bit | Make from `tool/make_icon.py` (same teal heart design) |
| Feature graphic | 1024 x 500 JPG or 24-bit PNG | TO MAKE: hero image + the name, no medical claims, no baked-in promises |
| Phone screenshots | 2 to 8, 16:9 or 9:16, min side 320 px | TO TAKE from a normal release build with fake example data and NO showcase banner |
| Tablet screenshots | optional | skip for now |

Suggested screenshots (in this order): home, pregnancy week, food list, meal ideas, medicine list,
emergency card, Anganwadi screen, Telugu or Hindi home.
Screenshot data must be clearly fake (no real names, phone numbers or medicines).
Image licence: the owner must still record which tool made the 3D images and confirm commercial-use
rights (`docs/image_assets.md` section 6) before they appear on the Play listing.

## 5. Other Play Console sections (separate drafts later)

- **Data safety form**: draft next. Release build permissions checked 1 Dec 2026: notifications,
  start after reboot (to keep reminders), biometric/fingerprint (app lock), vibrate. NO internet
  permission. Sharing and the dialler only happen when the user taps them.
- **Health apps declaration**: the app is a pregnancy information and tracking tool; it does not
  diagnose, treat, or replace care.
- **Content rating** questionnaire.
- **Target audience**: adults (18+); not designed for children.
- **Ads**: none.
- **Closed testing**: new personal developer accounts must test with a group of testers for a set
  time before production. Check the current rules when the account is created.

## 6. Translated listings (later)

Play allows a separate listing per language. Add Telugu (te-IN) and Hindi (hi-IN) after the English
listing is final; health wording in them needs review by a health professional who reads that language.
