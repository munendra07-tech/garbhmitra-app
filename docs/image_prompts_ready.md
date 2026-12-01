# GarbhMitra — image design plan and 13 ready-to-paste prompts

## Part 1. Design plan: where every picture goes

Already done (4): hero picture on the week card, and the water, rest and walk
cards. Still needed (13), shown below with **NEW**.

Home screen, top to bottom:

```
┌──────────────────────────────────────┐
│ 1. Week card + hero picture  (done)  │  hero_mother_garden
├──────────────────────────────────────┤
│ 2. Coming up (next check-up,         │  text only, no picture
│    next reminder)                    │
├──────────────────────────────────────┤
│ 3. Baby journey  NEW                 │  ONE plant picture, chosen by the
│    [ plant picture ]  "Week 20"      │  saved date: seed → sprout → bloom.
│    opens Pregnancy timeline          │  No date saved → seed picture.
├──────────────────────────────────────┤
│ 4. Your care  NEW                    │  3 picture cards in a row:
│ [Appointments][Medicines][Questions] │  care_appointment, care_medicines_list,
│ + small tiles: Timeline, Reminders   │  care_questions
├──────────────────────────────────────┤
│ 5. Indian kitchen  NEW               │  4 cards you swipe sideways:
│ [Dal-chawal][Roti-sabzi][Millets]    │  dal-chawal + millets open Food list,
│ [Fruit-curd]  →                      │  roti-sabzi + fruit-curd open Meal ideas
├──────────────────────────────────────┤
│ 6. Daily wellbeing  (done)           │  water, rest, walk
├──────────────────────────────────────┤
│ 7. Warning signs (red card)          │  NO picture on purpose: it must stand out
├──────────────────────────────────────┤
│ 8. More  NEW                         │  journey_learn → Learn
│ [Learn][My data][About]              │  journey_my_data → My data
│                                      │  journey_family → About
└──────────────────────────────────────┘
```

Why this order: the things a woman checks most (her week, what is coming up)
stay at the top; her own care records come next; food and wellbeing ideas
follow; the red warning card always sits on its own so it is never lost
among soft pictures.

Design rules Claude will follow when building it:
- Every card keeps its words in the app (so they can be translated), and
  still works with its colour and text if a picture fails to load.
- Each picture gets a short spoken description for screen-reader users.
- Pictures load at card size, so the app stays light on cheap phones.
- All pictures together stay under 2 MB.
- The plant stage is only a friendly marker of progress. It never shows or
  suggests the baby's size or health.

**Which tool to use.** Your earlier picture's file name starts with
`lucid-origin`, which is a model on Leonardo.ai. Use that **same tool and
model** for all 13 so the set matches the pictures already in the app. Check
that your Leonardo plan allows commercial use in an app before release.

**Order to make them (easiest first):** the 4 food pictures, then the 3 plant
pictures, then the 6 pictures with people. Send Claude any finished group;
you do not need all 13 at once.

## Part 2. The 13 prompts

Copy one whole prompt at a time into your image tool. Each prompt already
includes the style and the "avoid" list.

**How to work**
- Make **one picture per request**, not a collage or 3-panel image.
- Ask for **landscape 4:3**. If the tool cannot, any landscape shape is fine.
- Make 2–3 versions and keep the best. Zoom in on hands and faces before keeping it.
- If a picture has any words, letters or numbers in it, either make it again or
  tell Claude (it will crop them off if it can).
- Do the 3 plant pictures **in the same chat, one after another**, so the pot
  looks the same in all three.
- Save each picture with the file name shown (PNG or WebP is fine) into one
  folder **outside the project**, for example `D:\garbhmitra-images\`.
- Write down the tool name (for example ChatGPT, Gemini) and today's date.
  Claude needs this for the licence record.

**Check before keeping (reject if any are true)**
- Any text, numbers, logo or watermark.
- Pills, medicine strips, syringes, hospital beds, ultrasound, baby-in-womb,
  bare belly.
- Yoga poses, lifting, lying flat.
- Extra or twisted fingers, warped face.
- Luxury rooms, expensive gadgets, packaged health products.

---

## Baby journey (symbolic plant, never a baby)

**journey_stage1_seed**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A small round terracotta clay pot with dark soil and one tiny fresh green sprout just appearing, placed on a plain wooden surface, soft morning light from the left, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, centered with space around the pot, calm and hopeful. No text, no letters, no numbers, no logo, no watermark, no people, no baby.

**journey_stage2_sprout**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. The same small round terracotta clay pot with dark soil, now holding a young healthy green plant with six to eight leaves and one small closed bud, placed on a plain wooden surface, soft morning light from the left, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, centered, calm and hopeful. No text, no letters, no numbers, no logo, no watermark, no people, no baby.

**journey_stage3_bloom**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. The same small round terracotta clay pot with dark soil, now holding a full leafy green plant with several soft peach and lavender flowers in bloom, placed on a plain wooden surface, soft morning light from the left, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, centered, joyful and calm. No text, no letters, no numbers, no logo, no watermark, no people, no baby.

## Indian kitchen (food only, no people)

**kitchen_dal_chawal**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A simple steel plate with a mound of steamed white rice and a small steel bowl of yellow toor dal, fully cooked, homely, on a plain wooden table, soft natural window light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, centered, warm and inviting. No text, no letters, no logo, no watermark, no packaged products, no supplements.

**kitchen_roti_sabzi**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. Two soft wheat rotis on a simple steel plate with a small bowl of cooked green palak sabzi, homely, on a plain wooden table, soft natural window light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, centered, warm and inviting. No text, no letters, no logo, no watermark, no packaged products.

**kitchen_millets**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. Three small clay or steel bowls holding ragi, jowar and bajra grains, beside one cooked jowar bhakri on a plate, on a simple kitchen counter, soft natural window light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, centered, homely. No text, no labels, no letters, no logo, no watermark, no packaged products.

**kitchen_fruits_curd**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A small clay bowl of plain white curd beside a plate with one banana, one whole guava and a few peeled orange segments, on a plain wooden table, soft natural window light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, centered, fresh and simple. No text, no letters, no logo, no watermark, no packaged products.

## My care

**care_appointment**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A pregnant Indian woman in her late 20s with medium-brown skin, wearing a simple cotton salwar kameez with a dupatta, sitting and talking with a kind female community health worker in a plain sari who holds a small paper notebook, on the veranda of a simple rural health centre with a potted plant, soft morning light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, calm and respectful. No text, no letters, no logo, no watermark, no medical equipment, no medicines, no syringe, no hospital bed, natural hands.

**care_medicines_list**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A pregnant Indian woman in her early 30s with darker brown skin, wearing a simple cotton kurta, sitting at a small wooden table at home and calmly writing in a small notebook, a steel glass of water beside her, soft natural window light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, peaceful. No medicines, no pills, no tablets, no medicine strips, no bottles, no text, no readable writing, no letters, no logo, no watermark, natural hands.

**care_questions**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A pregnant Indian woman in her mid 20s with light-brown skin, wearing a simple cotton saree, sitting by an open window and writing on a small notepad with a pencil, thoughtful and calm, soft natural window light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender. No text, no readable writing, no letters, no logo, no watermark, no medical items, natural hands.

## Motherhood journey

**journey_family**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A pregnant Indian woman in a simple cotton saree sitting in a sunlit home courtyard with her husband and an older woman (her mother or mother-in-law), all three sharing tea in small steel cups, smiling warmly, a tulsi plant nearby, soft evening light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender, caring and respectful. No text, no letters, no logo, no watermark, no luxury interior, natural hands and faces.

**journey_learn**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A pregnant Indian woman in her late 20s wearing a simple cotton kurta, sitting upright on a simple wooden garden swing and reading a book, peaceful smile, green plants around, soft morning light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender. Book cover blank, no text, no letters, no logo, no watermark, natural hands.

**journey_my_data**
> Premium realistic 3D render in the style of a high-quality animated film, single image, landscape 4:3. A pregnant Indian woman with medium-brown skin wearing a simple cotton salwar kameez, sitting relaxed at home and holding a simple smartphone close to her chest, gentle reassured smile, a small potted green plant beside her, soft natural window light, gentle shadows, shallow depth of field, softly blurred warm ivory background, colour palette of sage green, warm ivory, soft peach and lavender. Phone screen blank or not visible, no text, no letters, no logo, no brand names, no watermark, natural hands.
