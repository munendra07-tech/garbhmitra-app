# GarbhMitra: Google Play Data safety form (DRAFT answers)

Written by Claude (AI) on 1 Dec 2026 from the code and the release build. NOT submitted.
The owner checks each answer and fills in the form in Play Console. Re-check before every release:
any new library, internet use, account or cloud backup changes these answers.

## 1. What the answers are based on (checked 1 Dec 2026)

- **Release build permissions** (merged manifest of `flutter build apk --release`): notifications,
  run after reboot (to keep reminders), biometric/fingerprint (app lock), vibrate.
  **No INTERNET permission.** The app itself cannot send anything off the phone.
- **Libraries** (`pubspec.yaml`): shared_preferences, flutter_local_notifications, timezone, intl,
  file_picker, flutter_tts, url_launcher, share_plus, image_picker, path_provider,
  flutter_secure_storage, cryptography, local_auth. No analytics, crash reporting, ads, Firebase or
  network library. No HTTP client in `lib/` (the only "http" text is source links shown on screen).
- **No account, no login** in the release build (the sign-in screens exist only in debug builds).
- Everything is saved on the phone, encrypted (AES-256-GCM, key in Android Keystore). Android cloud
  backup is off.

Google's rules (Play Console Help, "Provide information for Google Play's Data safety section",
https://support.google.com/googleplay/android-developer/answer/10787469, read 1 Dec 2026; last
change-log entry seen: 5 Dec 2023):
- "Collect" means sending data **off the user's device**. Data processed only on the device does not
  need to be disclosed.
- "Share" means passing user data to a third party. A transfer **to another app on the phone** can
  count as sharing, BUT a transfer based on "a specific user-initiated action, where the user
  reasonably expects the data to be shared" is exempt.
- Apps that collect nothing must still complete the form and give a privacy policy link.

## 2. Draft answers

| Play Console question | Draft answer | Why |
|---|---|---|
| Does your app collect or share any of the required user data types? | **No** | No internet permission; nothing leaves the phone except when the user chooses to share (see section 3). |
| Is all user data encrypted in transit? | Not asked when the answer above is No. If shown: not applicable, nothing is sent. | |
| Do you provide a way for users to request that their data is deleted? | Not asked when No. If shown: **Yes**, "My data > Delete all my data" in the app, or uninstall the app. | |
| Independent security review | No (optional badge) | None done. |
| Privacy policy URL | [TO FILL] | Required even with no data collected. |

Expected result on the store page: **"No data collected"** and **"No data shared with third parties"**.

## 3. Things that leave the app only when the user acts (why they are not "sharing")

Each one starts only when the user taps a button, shows what will be sent, and the user picks the
other app themselves. This fits Google's user-initiated exemption. **This is a judgement, not a
settled rule:** Google's page does not mention the share sheet by name.

| Feature | What happens |
|---|---|
| Share with family, Summary for my doctor, Emergency card, contraction times | Text goes to the Android share sheet; the user chooses the app (WhatsApp, SMS...). Preview shown first. |
| Report a problem | Opens the share sheet with page, language, app version and the user's own words; the user sends it. |
| Save a copy | The user picks where to save the file with the phone's own file dialog (optional password). |
| Call buttons | Opens the phone dialler with the number filled in; the user presses call. |
| Open official search (Andhra Pradesh) | Opens the browser at a government page; the app sends no personal data. |
| Listen | Uses the phone's own text-to-speech voice (a system service). Note: some phone voices may use the internet; that is the phone's voice app, not GarbhMitra. |
| App lock | Android's own screen-lock/fingerprint check; GarbhMitra never sees the PIN or fingerprint. |

**Cautious alternative** (if the owner or a lawyer prefers): declare "Health info" and "Personal info"
as *shared*, purpose "App functionality", "users can choose". This is less accurate but cannot be
called under-disclosure. Recommendation: use the main answer (No), and keep this file as the record
of why.

## 4. When these answers must change

Update the form BEFORE releasing any version that adds: internet use, cloud backup (Firebase),
sign-in, analytics or crash reporting, ads, or any library that sends data. The Accounts and cloud
policy in `CLAUDE.md` says none of these are planned now.

## 5. Must match the privacy policy

The privacy policy (`docs/privacy_policy_draft.md`) must say the same thing: no data collected,
stored only on the phone, what the user can share themselves, how to delete. Google checks that the
form and the policy agree.
