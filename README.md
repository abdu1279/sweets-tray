# Sweets Tray — صينية الحلا

A warm, tactile, completely offline Arabic hospitality block-puzzle game built for Android in **Godot 4.8 (GDScript)**. Portrait, one-finger play, zero ads, zero purchases, and zero internet permission.

---

## Features

### Core Gameplay
- **8×8 Brass Sweets Tray**: Drag and drop pieces from the 3-piece lower shelf onto empty cells. No rotation, no timer. A fresh set of 3 pieces arrives once all 3 are placed.
- **42 Block Shapes & Gentle Progression**: 1-cell, 2/3/4/5-cell lines (H & V), 2×2 & 3×3 squares, 2×3 & 3×2 rectangles, small L (4 orientations), big L (4 orientations), L & J (all 8 orientations), T (4 orientations), S & Z (all 4 orientations), 2- and 3-cell diagonals, and 5-cell plus shape. Large/awkward pieces start rare and scale gently with score.
- **Fair Piece Generator**: Guarantees at least one legal placement in every new set of 3 whenever the board allows any legal move.
- **5 Distinct Sweets** (recognizable by silhouette & texture, plus optional Colorblind Patterns):
  - **Baklava** (`#D9A441`) — Golden layered diamond with crushed pistachio topping
  - **Kunafa** (`#E07B2D`) — Orange shredded kataifi square
  - **Date Maamoul** (`#C8955A`) — Round cookie with traditional radial pressed pattern
  - **Luqaimat** (`#A9551F`) — Glossy syrup-glazed dough ball cluster with sesame seeds
  - **Rose Turkish Delight** (`#D9738B`) — Powdered pink cube with rose swirl
- **Exact Scoring**:
  - `10` points per placed cell
  - `100` points per cleared line; clearing multiple lines at once multiplies by the number of lines
  - Single-sweet full line: `×2`
  - Consecutive line-clearing moves (combo): `+0.5×` per step (`1.0×`, `1.5×`, `2.0×`, …)
  - Perfect Clear (empty board): `+1000` bonus, `+30` coins, and rose petal fireworks

### Signature Hospitality Features
1. **Coffee Pot (Dallah — الدلّة)**: Fills from combos and line clears. When full, tap the Dallah and tap any 3×3 region on the tray to pour Arabic coffee and clear it — serving as your rescue when no pieces fit.
2. **Guests**: Rotating illustrated characters sit above the tray with live orders (e.g., *"2 Kunafa lines"* — a cleared line counts if it has 5+ Kunafa cells). Fulfilling orders awards coins and a happy reaction.
3. **Golden Date**: Appears rarely inside a piece; clearing it triggers a golden burst that clears every remaining cell of that same sweet type across the board.
4. **Majlis Room & 4 Themes**: Spend coins to decorate the traditional Majlis visible behind the Main Menu (carpets, swaying lanterns, coffee cups, floor cushions) and unlock 4 warm, non-neon themes: *Morning Majlis*, *Desert Sunset*, *Ramadan Night*, and *Eid Celebration*.
5. **Daily Tray**: Deterministic offline daily puzzle seeded from the local calendar date, complete with a monthly calendar of gold stamps.
6. **Three Modes + Interactive Tutorial**: *Classic* (with full mid-round autosave and Continue button), *Guest Journey* (60 curated levels across 4 themed chapters), *Daily Tray*, and a <1-minute interactive tutorial.
7. **Arabic (RTL) & English**: Full Arabic shaping (Amiri & Tajawal fonts), live RTL/LTR switching, reduced-motion mode, colorblind patterns, and original calm oud loop + tactile SFX.

---

## Project Structure

```text
sweets-tray/
├── project.godot
├── export_presets.cfg
├── scenes/Main.tscn
├── scripts/
│   ├── core/       # SweetTypes, ShapeCatalog, PieceData, BoardModel, ScoreEngine,
│   │               # PieceGenerator, GuestSystem, JourneyLevels, DailyTray, MajlisCatalog, SaveManager
│   ├── autoload/   # GameState, L10n, ThemePalette, AudioManager
│   ├── art/        # SweetRenderer, MajlisScene, GuestView, DallahView, UIStyle
│   ├── game/       # BoardView, TraySlotView, FloatingDragPiece, EffectsOverlay, TutorialOverlay, GameScreen
│   └── ui/         # AppRoot, SplashScreen, MainMenu, JourneyScreen, DailyScreen, MajlisScreen,
│                   # PauseOverlay, GameOverOverlay, SettingsOverlay
├── assets/
│   ├── fonts/      # Amiri & Tajawal (SIL OFL 1.1)
│   └── audio/      # Original synthesized oud loop & tactile SFX
├── tests/run_tests.gd
├── tools/
│   ├── generate_audio.py
│   └── CaptureScreenshots.tscn / capture_screenshots.gd
├── build/sweets-tray-debug.apk
└── SOURCES.md
```

---

## Running Tests & Building

### 1. Run Automated Core Tests (Headless)
```bash
godot --headless --path . --script res://tests/run_tests.gd
```
Covers all 42 shapes, placement/bounds, multi-line & single-type & combo scoring, perfect clear, Golden Date cascade, Dallah 3×3 pour & rescue, piece generator legal-move guarantees & difficulty curve, game over rules, Guest 5+ sweet orders, all 60 Journey levels, Daily Tray determinism, and JSON save/load persistence.

### 2. Regenerate Original Audio (Optional)
```bash
python3 tools/generate_audio.py
```

### 3. Capture Visual QA Screenshots (Linux + Xvfb)
```bash
LIBGL_ALWAYS_SOFTWARE=1 xvfb-run -a -s "-screen 0 720x1280x24" \
  godot --path . --rendering-driver opengl3 --windowed --resolution 720x1280 \
  --audio-driver Dummy res://tools/CaptureScreenshots.tscn
```

### 4. Export Android Debug APK
```bash
godot --headless --path . --export-debug "Android" build/sweets-tray-debug.apk
```
Install on a connected Android device:
```bash
adb install -r build/sweets-tray-debug.apk
```
