# GarbhMitra — illustrations needed for the image-rich home screen

Status (9 Nov 2026): **16 of 17 in the app.** The 13-image set arrived as
`garbhmitra_13_individual_3d_images.zip`; 12 are in `assets/images/garbhmitra/`
and on the home screen. `care_medicines` was **not used** because it shows a
pill bottle and tablets (against the rules below); the Medication card shows an
icon until a replacement without medicines is supplied. The supplied names
differ from the plan below (for example `food_*`, `more_*`); the app uses the
supplied names. Earlier status: the owner chose a
**premium realistic 3D** style (9 Nov 2026). That cannot be drawn in code,
and Claude had no image-generation tool, so the owner generates the images
with an AI image tool, checks each one against the rules below, and saves
them with the exact file names into `assets/images/`. Claude then converts,
compresses and builds the screen.

The code-drawn plant and water-tumbler pictures already in `assets/images/`
(from `tool/make_illustrations.py`) were a style test the owner rejected.
They are not used by the app and will be replaced by the generated images.

## 1. Rules for every image

**Licence.** Use a tool whose terms allow commercial use in a published app.
Keep a note of the tool, date and prompt for each image (section 6).

**People.**
- Indian women, shown with dignity and calm; vary skin tones, body types,
  ages (20s–30s) and regions.
- Varied, modest everyday clothing: cotton saree, salwar kameez, kurta.
  Not bridal or luxury.
- Simple homes, gardens, courtyards and kitchens many families would
  recognise. No luxury interiors, no gym equipment.
- Hands, faces and fingers must look natural. Reject images with extra
  fingers, warped faces or strange text.

**Medical safety (section 5 of the project instructions).**
- No pictures of a baby inside the womb, no anatomy, no ultrasound images,
  no sizes, no medicines, no injections, no hospital equipment.
- No poses or exercises that could look like advice (no yoga postures,
  no lifting, no lying flat). Gentle sitting, walking slowly or resting only.
- Food must look ordinary, home-cooked and fully cooked; no raw eggs, no
  alcohol, no supplements, no packaged health products.
- Nothing frightening or sad.

**Style (same for all, so they look like one set).**
- Premium realistic 3D render, like a high-quality animated film: soft
  natural window or morning light, gentle shadows, soft depth of field,
  warm and calm. Realistic skin, fabric and food textures, but friendly,
  never clinical.
- Gentle Garden palette: sage green `#A8BFA3`, deep sage `#4E6B53`, warm
  ivory `#FBF7F0`, peach `#F7D3C1`, lavender `#D9D0EE`.
- Plain warm ivory background `#FBF7F0` (or transparent), no busy
  backgrounds.
- **No text, letters, numbers, logos or watermarks inside the image.**
  All words come from the app so they can be translated.

**Shared style prompt** (add to the start of every prompt below):

> Premium realistic 3D render in the style of a high-quality animated
> film, soft natural morning light, gentle shadows, shallow depth of field,
> warm calm mood, realistic textures, colour palette of sage green, warm
> ivory, soft peach and lavender, softly blurred warm ivory background,
> centered composition, high detail, no text, no letters, no logos,
> no watermark,

**Avoid list** (add as a "negative prompt" if the tool has one, or end the
prompt with "avoid:"):

> text, letters, watermark, logo, extra fingers, distorted hands, distorted
> face, medical equipment, hospital bed, syringe, pills, ultrasound, x-ray,
> exposed belly skin, revealing clothing, dark or gloomy lighting, cluttered
> background, luxury interior

**Tips for good results**
- Generate 3–4 versions of each image and keep the best one.
- Check hands and faces closely at full size before keeping an image.
- Ask for 4:3 landscape (or crop to it afterwards). Save as PNG if WebP is
  not offered; Claude will convert and compress.
- Keep the same tool and settings for the whole set so they match.

## 2. Technical format

| Use | Size (pixels) | Format | Max file size |
|---|---|---|---|
| Hero | 1200 × 900 | WebP (or PNG, Claude will convert) | 180 KB |
| Card images | 800 × 600 | WebP (or PNG) | 90 KB each |

Total for all images should stay under about 2 MB, so the app stays light
on phones with little storage and mobile data. Keep the main subject in the
centre 80% of the image, because cards may crop the edges slightly.

## 3. The images (17)

### Pregnancy progress (hero) — 1 image
| File name | What it shows | Prompt (after the shared style prompt) |
|---|---|---|
| `hero_mother_garden.webp` | Main home picture | a calm Indian pregnant woman in a simple cotton saree sitting on a garden bench under a neem tree, gently resting one hand on her belly, smiling softly, potted tulsi plant and flowers nearby, morning light |

### Baby journey — 3 images
To stay medically safe these are **symbolic**, not pictures of the baby:
a plant growing over the three stages of pregnancy.

| File name | Stage | Prompt |
|---|---|---|
| `journey_stage1_seed.webp` | First trimester | a small clay pot with soil and a tiny green sprout just appearing, soft morning light |
| `journey_stage2_sprout.webp` | Second trimester | the same clay pot with a young healthy plant with several leaves and a small bud |
| `journey_stage3_bloom.webp` | Third trimester | the same clay pot with a full plant and soft peach and lavender flowers in bloom |

### Indian kitchen — 4 images
| File name | Shows | Prompt |
|---|---|---|
| `kitchen_dal_chawal.webp` | Dal and rice | a steel plate with steamed rice and yellow toor dal in a small bowl, on a simple wooden table |
| `kitchen_roti_sabzi.webp` | Roti and greens | two wheat rotis with a bowl of palak sabzi, on a simple wooden table |
| `kitchen_millets.webp` | Millets | ragi, jowar and bajra grains in small bowls with a jowar bhakri, simple kitchen counter |
| `kitchen_fruits_curd.webp` | Fruit and curd | a bowl of curd with a banana, a guava and orange slices on a plate |

### My care — 3 images
| File name | Card | Prompt |
|---|---|---|
| `care_appointment.webp` | Appointments | a pregnant Indian woman in salwar kameez talking with a kind female health worker holding a notebook, simple clinic veranda |
| `care_medicines_list.webp` | Medication list | a pregnant Indian woman at home calmly writing in a small notebook beside a glass of water (no medicines shown) |
| `care_questions.webp` | Questions for my doctor | a pregnant Indian woman writing questions on a small notepad, thoughtful and calm, sitting by a window |

### Companion (daily wellbeing) — 3 images
Decided by the owner (9 Nov 2026): the Companion section is **daily
wellbeing cards**: water, rest and breaks, gentle movement. Each card opens
an existing screen: water and rest open **Daily reminders** (to set a
reminder); gentle movement opens **Learn** ("Staying active", still draft).
No advice is written on the cards until the clinical review approves it.

| File name | Card | Prompt |
|---|---|---|
| `wellbeing_water.webp` | Daily reminders (water) | a pregnant Indian woman in a kurta holding a steel glass of water, relaxed, at home |
| `wellbeing_rest.webp` | Rest and breaks | a pregnant Indian woman resting on a chair with her feet up on a low stool, cushion behind her back, calm |
| `wellbeing_walk.webp` | Gentle movement | a pregnant Indian woman walking slowly on a garden path with a family member beside her, evening light |

### Motherhood journey — 3 images
| File name | Use | Prompt |
|---|---|---|
| `journey_family.webp` | Family support | a pregnant Indian woman with her partner and an older woman sharing tea in a courtyard, warm and caring |
| `journey_learn.webp` | Learn section | a pregnant Indian woman reading a book in a garden swing, peaceful |
| `journey_my_data.webp` | My data / privacy | a pregnant Indian woman holding a simple phone close, relaxed, with a small green leaf beside her (phone screen blank) |

## 4. Not to be made as a picture

- **Warning Signs** stays a clear red card with text and an icon, not a
  soft illustration, so it is never missed.
- Week numbers, due dates and all words stay as app text, never inside images.

## 5. How Claude will use them

- Save files as `assets/images/<file name>`; Claude registers
  `assets/images/` in `pubspec.yaml` only once the files exist.
- Images get a short spoken description (from `app_en.arb`) for screen
  readers, and load at the right size for each card to save memory.
- If an image ever fails to load, the card still shows its text and colour.

## 6. Record for each image (fill in)

**Owner confirmation (1 Dec 2026):** the owner confirmed that all images in `assets/images/` may be used publicly (in the app, on GitHub and on the website). The tool used is not recorded below.

| File name | Tool used | Date | Licence allows commercial app use? | Checked against section 1? |
|---|---|---|---|---|
| hero_mother_garden.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes: no text, no medical items, calm pose. Added to the app, cropped to 3:2, 40 KB |
| wellbeing_water.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. Cropped from the owner's 3-panel image; the baked-in text ("Drink plenty of water") was cropped off because it was unreviewed advice and could not be translated. 41 KB |
| wellbeing_rest.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. Same source; text ("Sleep well, feel better") cropped off. 26 KB |
| wellbeing_walk.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. Same source; text ("Stay active & healthy") cropped off. 29 KB |

The wellbeing source file was named `lucid-origin_...jpg`, which suggests
Leonardo.ai (Lucid Origin model). The owner should confirm.

Set of 13 from `garbhmitra_13_individual_3d_images.zip` (9 Nov 2026), all in
`assets/images/garbhmitra/`. Every file: white rounded corners from the source
sheet trimmed (about 3.5% each side), re-saved as WebP quality 88. Source
pictures are small (about 220–490 px wide), so they look slightly soft on
large phones; higher-resolution versions can replace them with the same names.

| File name | Tool used | Date | Licence allows commercial app use? | Checked against section 1? |
|---|---|---|---|---|
| journey_seed.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. Symbolic seed, no baby. 14 KB |
| journey_sprout.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. 13 KB |
| journey_bloom.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. 16 KB |
| care_appointments.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes after crop: stethoscope (medical equipment) cropped off the bottom. 6 KB |
| care_questions.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. "?" and "..." are symbols, not words. 8 KB |
| care_medicines.webp | (owner to fill in) | 9 Nov 2026 | — | **Rejected:** pill bottle and loose tablets. Not in the app. |
| food_dal_chawal.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. 20 KB |
| food_roti_sabzi.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. 22 KB |
| food_millets.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. 24 KB |
| food_fruit_curd.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes after crop: imported blueberries (expensive) cropped off the right. 10 KB |
| more_learn_reading.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. 34 KB |
| more_my_data.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. Chart bubble is a symbol, no text. 22 KB |
| more_family_tea.webp | (owner to fill in) | 9 Nov 2026 | (owner to confirm) | Yes. 33 KB |

Note for a future set: the women in this set look alike (similar faces and
light skin). Section 1 asks for varied skin tones, ages and regions; ask for
this when making replacements.

Sign-in set (11 Nov 2026), in `assets/images/auth/`, cut from the owner's two
sign-in mockup sheets (8 phone screens each). Only the pictures were cut; every
bit of text, the mockup logo and the status bar were left out. Re-saved as WebP
quality 88. They are small (about 250-360 px wide), so they look a little soft
on big screens; a full-size export from the same tool would fix that.

| File name | Tool used | Date | Licence allows commercial app use? | Checked against section 1? |
|---|---|---|---|---|
| auth/auth_phone.webp | (owner to fill in) | 11 Nov 2026 | (owner to confirm) | Yes: phone with a shield and leaves, no text. 7 KB |
| auth/auth_register.webp | (owner to fill in) | 11 Nov 2026 | (owner to confirm) | Yes: pregnant woman in yellow holding a phone. 11 KB |
| auth/auth_code.webp | (owner to fill in) | 11 Nov 2026 | (owner to confirm) | Yes: envelope with a green tick. 5 KB |
| auth/auth_profile.webp | (owner to fill in) | 11 Nov 2026 | (owner to confirm) | Yes: woman in lavender with calendar, stethoscope and list icons (no medicines). 21 KB |
| auth/auth_done.webp | (owner to fill in) | 11 Nov 2026 | (owner to confirm) | Yes: green tick with leaves. 6 KB |
