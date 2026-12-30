# Asset Sources & Licenses — Sweets Tray (صينية الحلا)

Every asset bundled in **Sweets Tray** is either 100% original (created specifically for this project) or licensed under an open-source font license (SIL OFL 1.1). No proprietary, scraped, or unlicensed assets are used.

---

## 1. Typography (SIL Open Font License 1.1)

| Asset | Files | Creator / Project | License | Source |
| :--- | :--- | :--- | :--- | :--- |
| **Amiri** (Arabic calligraphic display & headings) | `assets/fonts/Amiri-Regular.ttf`, `assets/fonts/Amiri-Bold.ttf` | The Amiri Project Authors (Khaled Hosny / Alif Type) | SIL OFL 1.1 | `https://github.com/google/fonts/tree/main/ofl/amiri` |
| **Tajawal** (Arabic & Latin UI body/buttons) | `assets/fonts/Tajawal-Regular.ttf`, `assets/fonts/Tajawal-Medium.ttf`, `assets/fonts/Tajawal-Bold.ttf` | Boutros International | SIL OFL 1.1 | `https://github.com/google/fonts/tree/main/ofl/tajawal` |

---

## 2. Visual Art, Sweets, Majlis & UI

All visual elements are **100% original** works created for this project:
- **App Icon**: `icon.svg` — original handcrafted SVG depicting the brass sweets tray with all five sweets.
- **Five Iconic Sweets & Golden Date**: `scripts/art/SweetRenderer.gd` — original procedural vector illustrations (Baklava diamond with pistachio crumbs, Kunafa shredded square, pressed Date Maamoul round cookie, glossy Luqaimat trio with sesame seeds, powdered Rose Turkish Delight cube, Golden Date badge, and high-contrast colorblind pattern overlays).
- **Brass Sweets Tray & Effects**: `scripts/game/BoardView.gd`, `scripts/game/EffectsOverlay.gd`, `scripts/ui/SplashScreen.gd`.
- **Majlis Room & Themes**: `scripts/art/MajlisScene.gd` — original animated room architecture, arched windows, desert dunes, Ramadan crescent/stars, Eid bunting, swaying lanterns, carpets, cushions, and coffee set.
- **Hospitality Guests & Dallah**: `scripts/art/GuestView.gd`, `scripts/art/DallahView.gd`.

---

## 3. Audio (Music & Sound Effects)

All 14 WAV audio files under `assets/audio/` are **100% original**, procedurally synthesized locally via `tools/generate_audio.py` using pure Python DSP (no external samples or loops):
- `oud_loop.wav` — Calm seamless Maqam Hijaz oud melody (Karplus-Strong plucked string synthesis + warm majlis room reverb).
- `ceramic_place_0.wav`, `ceramic_place_1.wav`, `ceramic_place_2.wav` — Warm porcelain/wood modal tap variations.
- `pickup_soft.wav`, `invalid_wood.wav`, `ui_tap.wav` — Tactile UI & drag-drop feedback sounds.
- `clear_chime.wav` — Plucked harmonic chime (pitch-shifted along ascending musical intervals by `AudioManager.gd` as combos increase).
- `coffee_pour.wav` — Resonant liquid pour + rising pitch fill + steam + porcelain finjan clink.
- `golden_sparkle.wav`, `guest_happy.wav`, `perfect_clear.wav`, `lid_lift.wav`, `game_over.wav` — Original musical hospitality flourishes.

---

## 4. Engine

- **Godot Engine 4.8-stable** — MIT License (`https://godotengine.org`).
