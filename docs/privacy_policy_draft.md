# GarbhMitra privacy policy (DRAFT)

> **Status: DRAFT written by Claude on 10 Nov 2026 from the app's current
> code. It is not legal advice.** Before publishing:
> 1. Fill in every `[bracket]`.
> 2. Have it checked by a qualified person for Indian law (for example the
>    Digital Personal Data Protection Act, 2023 and its rules) and for
>    Google Play's current User Data and Health apps policies.
> 3. Publish it on a public web page (Google Play needs a link) and update
>    the "Last updated" date. Update it whenever the app starts saving or
>    sending anything new.
>
> Facts checked in the code on 10 Nov 2026 (storage updated 11 Nov 2026):
> no account, no server, no analytics, no advertising; data in the app's
> own storage on the phone (SharedPreferences, each value AES-256-GCM
> encrypted, key in the Android Keystore; Android backup and device
> transfer switched off); notifications are scheduled on the phone. The debug
> build has the INTERNET permission (Flutter adds it for development).
> CHECKED 1 Dec 2026: the release build's merged manifest has NO INTERNET
> permission (only notifications, run after reboot, biometric, vibrate), so
> the policy may say the app itself does not use the internet. Re-check
> before each release. Must match `docs/play_data_safety_draft.md`.

---

**Last updated:** [date]

**Who we are.** GarbhMitra is a free pregnancy companion app made by
Munendra, an independent developer in India.
Contact: garbhmitra.feedback@gmail.com.

## The short version

- You do not need an account.
- Everything you enter stays **on your phone**. We do not receive it.
- We do not sell, share or show adverts.
- You can see and delete everything from **My data** in the app.

## What the app saves

Only what you type or choose in the app:

- your pregnancy date (last period date or due date),
- your diet choice and the foods you tick as "at home",
- medicines you write down, with the instructions you type, and their
  reminder times,
- appointments (title, date, time, place, private notes) and reminder choice,
- daily reminders you set (water, a short break, a short walk, or your own
  words),
- questions you write for your doctor.

This is health-related information, so treat your phone with care.

## Where it is saved

In GarbhMitra's own storage on your phone, encrypted with a key that is
kept in your phone's secure key store and never leaves the phone.
GarbhMitra has no server and does not send this information to us or anyone
else. The app is also excluded from Android's automatic backup and
phone-to-phone transfer, so your phone does not copy it to your Google
account either. Anyone who can unlock your phone and open the app may be
able to see it, unless you switch on the app lock in My data, which asks for
your phone's own PIN, pattern or fingerprint (GarbhMitra never sees them). MCP card photos are kept in the app's private folder (not
encrypted by the app). Reminder text is kept by your phone's notification
system until the reminder is shown.

## Reminders

Reminders are scheduled by your phone. Reminder text shows only what is
needed (for example a medicine name and time, or an appointment title and
time); private appointment notes are never shown in a reminder. Reminders
can be late or missed, so do not rely on them alone.

## Saving a copy (backup)

If you tap **Save a copy** in My data, the app creates a file with your
data and your phone asks where to save it. The file goes only where you
choose (for example your phone's storage or your own cloud drive), and the
rules of that place then apply. You can choose to protect the file with a
password: it is then encrypted (AES-256-GCM, with a key made from your
password by Argon2id) and cannot be opened without the password. The
password is not stored anywhere, so if you forget it, no one (including
us) can open that copy. A copy without a password is readable by anyone
who has the file: keep it private.
**Restore from a copy** reads a file you choose and replaces the data on
the phone.

## Reporting a problem

Health pages have a **Report a problem with this page** button. It opens
your phone's own share screen with a short message: the page name, the
app language, the app version, the kind of problem you chose and any
words you add. Nothing else from the app is included. The message is sent
only if you choose to send it, through your own email or messaging app,
to garbhmitra.feedback@gmail.com (or wherever you choose). Please do not
write personal health details in it. We use reports only to correct the
app's information.

## Read aloud

If you tap **Read aloud**, the text on the screen is passed to your phone's
own text-to-speech service to be spoken. GarbhMitra does not record your
voice. Some phone speech services may use the internet; this is controlled
by your phone's settings, not by GarbhMitra.

## Phone permissions

- **Notifications**, to show the reminders you set.
- **Run at start-up** (receive boot completed), so reminders still work
  after the phone restarts.
- [Add any permission the release build declares, after checking it.]

## Your choices and rights

- **See** your data: open My data.
- **Correct** it: edit it in the matching screen.
- **Delete** it: My data → Delete all my data, or uninstall the app.
- Questions or complaints: garbhmitra.feedback@gmail.com. [Add any grievance officer or
  process required by law, after legal review.]

## Children

GarbhMitra is meant for adults. [Confirm the age wording with your legal
adviser.]

## Medical note

GarbhMitra does not diagnose, prescribe or change treatment, and it is not
a replacement for your doctor, nurse or ASHA worker. In an emergency call
112 or go to the nearest hospital.

## Changes to this policy

If the app changes what it saves or sends, we will update this page and the
"Last updated" date, and tell you in the app.
