# Moving House Assistant — full launch package

## 1. The core idea, sharpened

The pain point isn't "we need to pack" — it's "we packed three weeks ago and now nobody remembers which box the coffee machine is in." Your app's entire value is turning a photo into a searchable memory of what's inside a sealed box. That's the whole product. Everything else (room organization, checklists) supports that one core loop: **photograph → auto-remember → search later.** Keep that loop the fastest, simplest thing in the app — one tap to snap a box, one search bar to find anything.

---

## 2. Should you target only women/girls, or general?

**Recommendation: general audience — this isn't a gendered use case.**

Moving house is a household-level decision made jointly by whoever's relocating — couples, families, roommates, solo renters, of any gender. Unlike a beauty tracker or a baby app, there's no natural gender skew in who manages a move; framing it "for her" would actively shrink your addressable market for no benefit. Instead, niche by **life-stage and moving frequency**, which is where the real audience clusters are:

| Niche segment | Why it's a strong beachhead |
|---|---|
| **Young urban renters (22–35)** *(recommended primary)* | Move most frequently (every 1–2 years), highest smartphone/app adoption, most likely to discover you via TikTok/Instagram, least likely to hire full-service movers (so they need the organization help most). |
| Families relocating | Larger moves, more boxes, higher willingness to pay for a premium tier — good phase-2 expansion audience once you have retention data. |
| Long-distance/international movers | High-stress, high-value use case (boxes in storage for weeks/months) — great for a premium "extended memory" feature later. |

**So: general product, marketed first to young urban renters as your fastest-adopting beachhead, expanding to families and long-distance movers as you grow.**

---

## 3. Naming

| Name | Why it works | Watch-outs |
|---|---|---|
| **BoxWise** *(recommended)* | Clean, implies smart/organized, easy to say, works as both app name and verb ("just BoxWise it"). | Check app store collisions before finalizing. |
| PackMind | Emphasizes the "remembers for you" angle. | Slightly less catchy to say aloud. |
| MoveMate | Friendly, companion-style naming (consistent with a "moving buddy" feel). | Generic — many "Mate" apps exist. |
| BoxIQ | Techy, implies smart recognition. | Feels a bit cold/corporate vs. the other options. |

**Recommendation: BoxWise.** App store listing as **"BoxWise: Smart Moving & Box Tracker."**

## 4. Tagline options

- **"Know what's in every box, instantly."** *(primary — direct payoff of the core feature)*
- "Never open the wrong box again."
- "Snap it. Pack it. Find it later."
- "Your move, remembered."

---

## 5. Brand voice & visual direction

- **Tone:** practical, reassuring, a little playful — like a friend who's really good at organizing helping you through a stressful week. Never corporate-logistics, never overly cutesy.
- **Color palette:** confident but calm — deep teal or navy as the anchor, warm amber/mustard as an accent (evokes cardboard box + packing tape without being literal), off-white background.
- **Typography:** clean, sturdy sans-serif (moving = trust and reliability) with a bold weight for numbers (box numbers are a core visual element — make them feel like a system, e.g. stenciled/stamped style).
- **Visual motif:** a numbered box icon with a small "eye" or magnifying glass — reinforcing "we remember what's inside." Use this consistently as the loading icon, empty-state icon, and marketing mark.

---

## 6. App-build prompt (Flutter, iOS & Android)

Use this as the prompt for an AI app builder, developer, or dev team brief.

> Build a cross-platform mobile app called **BoxWise** using **Flutter**, targeting both **iOS and Android** from a single codebase. The app helps people moving house organize, remember, and find the contents of their packed boxes.
>
> **Core data model:** a Move (the overall relocation), containing Rooms (e.g., Kitchen, Bedroom), each containing numbered Boxes. Each Box has: a photo (or multiple photos), an auto-generated or user-edited list of contents, a room assignment, a status (packed / in transit / unpacked), and optional notes ("fragile," "open first").
>
> **Core flows:**
> 1. **Start a move** — user creates a new "Move" (e.g., "Apartment → New House, July 2026") and adds rooms.
> 2. **Add a box** — user taps a room, taps "+ Box," and photographs the box's contents (either the open box before sealing, or items laid out). The app auto-generates the next box number for that room (e.g., "Box 7 — Kitchen").
> 3. **Content recognition** — send the photo to an image-labeling/vision API (e.g., Google ML Kit on-device object detection, or a cloud vision API call) to auto-suggest a contents list (e.g., "coffee machine, mugs, cutlery tray"). Let the user quickly edit/confirm the suggested list — never rely on recognition being perfect; always editable.
> 4. **Search** — a single, prominent search bar: user types or speaks "coffee machine" and the app returns "Box 7 — Kitchen" instantly, with the box photo shown for visual confirmation. Support fuzzy/partial matches.
> 5. **Room & box browser** — a visual grid of rooms, each expandable into its numbered boxes with thumbnail photos — like a photo album, not a spreadsheet.
> 6. **Move-day mode** — a simplified checklist view for the day of the move itself: mark boxes as loaded/unloaded, sorted by room, with a progress indicator per room.
> 7. **Packing checklist (secondary feature)** — optional pre-move checklist (change of address, utilities, etc.) — keep this secondary to the core box-tracking loop, not the main screen.
>
> **Design requirements:** Flutter Material 3 (Android) / Cupertino-aware widgets (iOS) as appropriate for platform-native feel, deep teal/navy + warm amber palette, sturdy clean sans-serif type, numbered-box visual motif throughout, camera-first UI (the "add box" flow should open the camera in one tap from anywhere in the app).
>
> **Technical notes:**
> - Use Flutter's `camera` and `image_picker` packages for photo capture.
> - Use on-device ML Kit (or a cloud vision API if offline use isn't required) for object/content label suggestions from box photos.
> - Local persistence via `sqflite` or `hive` for offline-first use (moving day often has spotty connectivity) — sync to cloud storage only when online, for backup/restore across devices.
> - Implement full-text/fuzzy search over box contents locally so search works instantly without network dependency.
> - Support multiple photos per box and pinch-to-zoom for reviewing contents.
> - Build with iOS and Android platform channels only where strictly necessary — prioritize Flutter-native packages first to keep a single codebase maintainable.

---

## 7. 10 social media posts (concepts + captions)

1. **The "where is it" pain point** — video of someone frantically opening boxes looking for something. *"Day 3 of unpacking. Still can't find the coffee machine. There's a better way."*
2. **The payoff demo** — screen recording: type "coffee machine," instantly see "Box 7 — Kitchen." *"You: where's the coffee machine? BoxWise: Box 7. That's it. That's the app."*
3. **Snap-and-forget** — quick video of sealing a box after a photo. *"Snap it before you tape it shut. We'll remember the rest."*
4. **Move-day chaos, solved** — split screen: chaotic pile of unlabeled boxes vs. BoxWise's organized room view. *"Same move. Very different Tuesday."*
5. **Relatable moving meme** — text-based post: *"Things that go missing during a move: the remote, one shoe, your patience. Not anymore (well, two out of three)."*
6. **Feature spotlight — Move-day mode** — screen recording of checking off boxes as they're loaded. *"Loading the truck? Check boxes off room by room. No guesswork."*
7. **UGC-style testimonial** — person talking to camera post-move. *"I moved twice last year and lost my mind both times. This time I actually knew where everything was."*
8. **Renter-specific angle** — post targeting the young-renter niche. *"Moving apartments again? Every renter's 1-year ritual, made slightly less chaotic."*
9. **Before/after unpacking** — satisfying video of unpacking guided by the app instead of guessing. *"Unpack smart, not box-by-box roulette."*
10. **Launch/CTA post** — clean app icon + tagline. *"Know what's in every box, instantly. BoxWise — link in bio."*

---

## 8. 5 ad video scripts (10 seconds each)

**Ad 1 — "Where Is It?"**
- 0–3s: Person opening box after box, frustrated, searching.
- 3–6s: Cut to phone — types "coffee machine" in BoxWise search.
- 6–9s: Instant result: "Box 7 — Kitchen." Person grabs the right box immediately.
- 9–10s: Logo: *"BoxWise. Know what's in every box."*

**Ad 2 — "Snap Before You Seal"**
- 0–3s: Hand photographing an open box of kitchen items with the app.
- 3–6s: Box gets taped shut, labeled "Box 7."
- 6–9s: Text: *"Snap it. Seal it. Forget it — we'll remember."*
- 9–10s: Logo.

**Ad 3 — "Move-Day Mode"**
- 0–4s: Movers/friends carrying boxes to a truck, phone in hand checking off boxes.
- 4–7s: Progress bar per room fills up on screen.
- 7–10s: *"Loading day, organized by room."* + logo.

**Ad 4 — "The Renter's Ritual"**
- 0–3s: Calendar flipping, "Move #3 this year" text overlay, young renter sighing.
- 3–7s: Cut to them calmly using BoxWise to pack, smiling instead of stressed.
- 7–10s: *"Moving again? At least make it easier this time."* + logo.

**Ad 5 — "Testimonial Style" (UGC feel)**
- 0–3s: Person talking directly to camera: *"I used to write on boxes with a Sharpie and still lose track."*
- 3–7s: Shows them searching an item in the app and finding it instantly.
- 7–10s: *"Now I just ask the app. — BoxWise"* + logo.

---

## 9. Product demo script (60–75 seconds, for App Store preview / YouTube)

> **[0–5s]** *(Open on a room full of unlabeled cardboard boxes)*
> Narrator (VO): "Every move starts the same way — boxes, everywhere, and no idea what's in them."
>
> **[5–15s]** *(Cut to phone. User opens BoxWise, taps "+ Box," photographs an open box of kitchen items)*
> "With BoxWise, just photograph a box before you seal it. We'll suggest what's inside — you just confirm."
>
> **[15–25s]** *(App auto-labels: "coffee machine, mugs, cutlery tray." Box gets assigned "Box 7 — Kitchen")*
> "Every box gets a number and a room — automatically organized as you pack."
>
> **[25–38s]** *(Weeks later — user types "coffee machine" into search bar)*
> "Weeks later, moved into the new place? Just ask. 'Where's the coffee machine?' Box 7. Kitchen. Done."
>
> **[38–50s]** *(Move-day mode — checking boxes off as they're loaded onto a truck, progress bar filling)*
> "On moving day, track every box by room as it's loaded and unloaded — nothing gets left behind."
>
> **[50–62s]** *(Quick montage: room browser with photo thumbnails, satisfied user unpacking with confidence)*
> "No more guessing. No more Sharpie labels you can't read. Just answers, instantly."
>
> **[62–75s]** *(Logo + tagline on screen)*
> "BoxWise. Know what's in every box, instantly. Available now on iOS and Android."

---

## 10. Growth & niche-to-general roadmap

1. **Phase 1 (0–6 months):** Market to young urban renters — the highest-frequency movers and fastest adopters. Post moving-day chaos content on TikTok/Instagram Reels (highly shareable, relatable pain point), partner with moving-supply brands (box/tape retailers) and renter-focused creators for cross-promotion.
2. **Phase 2 (6–12 months):** Expand to families relocating — introduce a premium tier for larger moves (unlimited boxes, multi-user shared move access so both partners can add boxes) and target family-moving content (school-year relocations, home-buying creators).
3. **Phase 3 (12+ months):** Partner with moving companies and storage facilities for B2B integrations (e.g., movers use BoxWise to hand clients an organized inventory) and add a "long-term storage" mode for items in storage units, which naturally extends usage well beyond the move itself — a strong retention and monetization lever.
