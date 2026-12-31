# Ned Word — UI Specification

This document records the earlier design baseline. The current implementation adds Word studio, a fox logo, shared illustration sheets and a teal theme. Settings now provides sound, age selection and progress reset. Use `docs/PLAN.md` for current delivery status. Android device validation remains pending. See `docs/development-validation.md` for completed checks.

An earlier screen and component specification, retained as a design reference.
Use the current source for implementation and the delivery checklist for status.

Generated from the source on 2026-09-26 against Flutter 3.47.5 (Material 3).
Every value below was read out of the code or measured at runtime — the
generated colour scheme and the resolved type ramp were dumped from a live
`ThemeData`, not estimated.

**Source of truth.** If this file and the code disagree, the code wins. The
token definitions live in `lib/core/theme/` and `lib/core/constants/`.

---

## 0. How to read this

| Topic | Convention |
|---|---|
| Units | Flutter logical pixels (dp). At 1× these map 1:1 to Figma px. Design at 1×. |
| Frame size | 390 × 844 (phone). Layouts are single-column and stretch; nothing is pinned to a fixed width. |
| Font | **Roboto** throughout. No custom font is bundled, so this is Flutter's Material 3 default. |
| Icons | **Material Symbols Rounded**. Dart names like `Icons.pets_rounded` map to the Figma icon `pets` in the Rounded style. |
| Opacity | `X @ 40%` means that colour at 40% alpha, composited over whatever is behind it. In Figma set the *fill* opacity, not the layer opacity, so text on top stays solid. |
| Line height | Material 3 stores a multiplier. Both the multiplier and the computed px are given. |
| Status bar | Body content sits inside a safe area. Reserve ~24 dp at the top for the status bar (in addition to the app bar). |

---

## 1. Colour

### 1.1 Brand palette

Hand-authored, in `lib/core/theme/app_colors.dart`. These are the saturated
accents; they are **not** part of the generated Material scheme.

| Token | Hex | Used for |
|---|---|---|
| `seed` | `#7C4DFF` | Input to the generated scheme (§1.2). Never painted directly. |
| `violet` | `#7C4DFF` | Verbs category, Adults age group, splash/home gradient start |
| `sky` | `#00B0FF` | Numbers category, Teens age group |
| `mint` | `#00C853` | Kids age group, and the `correct` state |
| `sunshine` | `#FFC107` | `coin` — score chips, hint button |
| `tangerine` | `#FF6D00` | Animals category |
| `coral` | `#FF5252` | `wrong` — lost lives, failure state |
| `bubblegum` | `#FF4081` | Colors category, splash/home gradient end |
| `teal` | `#00BFA5` | Objects category |

### 1.2 Semantic aliases

| Alias | Resolves to | Hex |
|---|---|---|
| `correct` | `mint` | `#00C853` |
| `wrong` | `coral` | `#FF5252` |
| `coin` | `sunshine` | `#FFC107` |

### 1.3 Generated colour scheme — Light

Produced by `ColorScheme.fromSeed(seedColor: #7C4DFF, brightness: light)`
(Material 3 `tonalSpot`). **These cannot be derived by eye from the seed** —
copy the hex values below.

| Role | Hex | Where it shows up |
|---|---|---|
| `primary` | `#63568F` | Filled button fill, outlined button text + border, StatChip default tint, WordChip accent, progress/icons |
| `onPrimary` | `#FFFFFF` | Filled button label |
| `primaryContainer` | `#E8DEFF` | LetterTile default fill |
| `onPrimaryContainer` | `#4B3E76` | LetterTile letter |
| `secondary` | `#615B71` | (not painted directly) |
| `surface` | `#FDF7FF` | — |
| `onSurface` | `#1C1B20` | App bar title, body copy, WordChip label |
| `onSurfaceVariant` | `#48454E` | Secondary/muted copy, sub-labels |
| `surfaceContainerHighest` | `#E6E1E9` | LetterTile fill when spent |
| `surfaceContainerHigh` | `#ECE6EE` | — |
| `outline` | `#79757F` | — |
| `outlineVariant` | `#CAC4CF` | Tile borders, empty hearts, unselected card borders |
| `error` | `#BA1A1A` | — |
| **scaffold background** | `#FDF7FF` | Every screen background (a warm near-white) |
| **card fill** | `#FFFFFF` | `Card` surfaces |

### 1.4 Generated colour scheme — Dark

`ColorScheme.fromSeed(seedColor: #7C4DFF, brightness: dark)`.

| Role | Hex |
|---|---|
| `primary` | `#CDBDFF` |
| `onPrimary` | `#34275E` |
| `primaryContainer` | `#4B3E76` |
| `onPrimaryContainer` | `#E8DEFF` |
| `secondary` | `#CBC3DC` |
| `surface` | `#141318` |
| `onSurface` | `#E6E1E9` |
| `onSurfaceVariant` | `#CAC4CF` |
| `surfaceContainerHighest` | `#36343A` |
| `surfaceContainerHigh` | `#2B292F` |
| `outline` | `#938F99` |
| `outlineVariant` | `#48454E` |
| `error` | `#FFB4AB` |
| **scaffold background** | `#141318` |
| **card fill** | `#36343A` |

The brand palette (§1.1) is **identical in both themes** — the accents are not
tone-mapped for dark mode.

### 1.5 Category tokens

| Category | Label | Colour | Icon (Rounded) |
|---|---|---|---|
| `animals` | Animals | `#FF6D00` tangerine | `pets` |
| `numbers` | Numbers | `#00B0FF` sky | `looks_one` |
| `colors` | Colors | `#FF4081` bubblegum | `palette` |
| `objects` | Objects | `#00BFA5` teal | `chair` |
| `verbs` | Verbs | `#7C4DFF` violet | `directions_run` |

### 1.6 Age-group tokens

| Level | Label | Sub-label | Colour | Icon (Rounded) |
|---|---|---|---|---|
| `kids` | Kids | Short, simple words | `#00C853` mint | `child_care` |
| `teens` | Teens | Longer everyday words | `#00B0FF` sky | `sports_esports` |
| `adults` | Adults | Tricky, advanced words | `#7C4DFF` violet | `school` |

### 1.7 Game-mode tokens

| Mode | Label | Sub-label | Icon (Rounded) |
|---|---|---|---|
| `scramble` | Word Scramble | Tap the letters to spell the word | `shuffle` |
| `order` | Word Order | Tap the words in A to Z order | `sort_by_alpha` |

Mode cards use `primary` for their accent, not a per-mode colour.

### 1.8 Word-placeholder palette

Missing word artwork falls back to a coloured tile (see `WordImage`, §4.6). The
colour is picked deterministically from the word's characters, so a given word
always gets the same one. Order matters — index = `hash(word) % 8`:

`0 #7C4DFF` · `1 #00B0FF` · `2 #00C853` · `3 #FFC107` · `4 #FF6D00` ·
`5 #FF5252` · `6 #FF4081` · `7 #00BFA5`

For mock-ups just pick any of the eight; the exact assignment is cosmetic.

---

## 2. Typography

Roboto. Weights are overridden from the Material 3 defaults to make the UI
read as chunky and child-friendly; sizes and metrics are the M3 defaults.
Values below are the **resolved** runtime styles.

| Role | Size | Weight | Line height | Letter spacing | Used on |
|---|---|---|---|---|---|
| `displaySmall` | 36 | **900** (M3: 400) | 1.22 → 44 | 0 | Home title, Result score number |
| `headlineMedium` | 28 | **800** (400) | 1.29 → 36 | 0 | Result verdict, Level-complete headline |
| `headlineSmall` | 24 | **800** (400) | 1.33 → 32 | 0 | *Defined in the theme but not used by any screen* |
| `titleLarge` | 22 | **800** (400) | 1.27 → 28 | 0 | Order prompt, section headings, empty-state title |
| `titleMedium` | 16 | **700** (500) | 1.50 → 24 | 0.15 | Clue text, settings section labels, feedback lines |
| `bodyLarge` | 16 | **500** (400) | 1.50 → 24 | 0.5 | Tagline, descriptive copy |
| `bodyMedium` | 14 | 400 | 1.43 → 20 | 0.25 | Default body |
| `bodySmall` | 12 | 400 | 1.33 → 16 | 0.4 | Settings footer |
| `labelLarge` | 14 | **700** (500) | 1.43 → 20 | 0.1 | "SCORE" caption |
| `displayLarge` | 57 | 400 | 1.12 → 64 | −0.25 | *unused* |

**Ad-hoc sizes** (set inline, not via the ramp):

| Where | Size | Weight |
|---|---|---|
| App bar title | 22 | 800 |
| Button label | 19 | 800 |
| Splash wordmark | 40 | 900 |
| Splash "Aa" monogram | 56 | 900 |
| Splash tagline | 17 | 600 |
| Home "Aa" monogram | 44 | 900 |
| Age card title | 24 | 900 |
| Age card sub-label | 15 | 600 |
| Category card title | 22 | 900 |
| Category card meta | 14 | 600 |
| Mode card title | 16 | 800 |
| Mode card sub-label | 12 | 600 |
| WordChip label | 20 | 800 |
| WordChip position badge | 14 | 900 |
| StatChip value | 16 | 800 |
| Game step counter | 16 | 800 |
| LetterTile letter | 44% of tile size | 900 |

Default fallback text (anything with no style) is **14 / 400**.

---

## 3. Spacing, shape, elevation, motion

### 3.1 Spacing

Not a strict 8-pt grid. Values actually in use: `2, 4, 6, 7, 8, 10, 12, 14, 16,
18, 20, 22, 24, 26, 28, 32`.

| Token | Value | Meaning |
|---|---|---|
| Page padding | **20** | `EdgeInsets.all(20)` on every screen body |
| Min touch target | **64** | Minimum height for all primary buttons and WordChips |
| Tile size | **64** | Default `LetterTile` edge (screens override — see §4.2) |

### 3.2 Corner radius

| Radius | Applied to |
|---|---|
| **999** (pill) | StatChip, progress bar |
| **36** | Splash monogram tile |
| **30** | Home monogram tile |
| **24** (`cardRadius`) | Card, age card, category card, WordImage |
| **20** | Buttons, mode card, age-card icon tile |
| **18** | WordChip, category-card icon tile |
| **16** | LetterTile, snackbar |
| **14** | — |
| Circle | Result verdict badge, WordChip position badge |

### 3.3 Elevation & shadows

Material elevation is **0 everywhere** (app bar, cards). Depth comes from two
hand-rolled shadows only:

| Element | Shadow |
|---|---|
| `LetterTile` (idle only) | `#000000 @8%`, blur 6, offset (0, 3), spread 0 |
| Splash monogram tile | `#000000 @18%`, blur 24, offset (0, 10), spread 0 |

`LetterTile` drops its shadow when spent or highlighted.

### 3.4 Motion

| Animation | Duration | Curve |
|---|---|---|
| LetterTile state change | 150 ms | `easeOut` |
| WordChip dim | 150 ms | linear |
| Splash logo pop (scale 0.7 → 1.0) | 700 ms | `easeOutBack` |
| Level-complete icon pop (scale 0.6 → 1.0) | 600 ms | `easeOutBack` |
| Splash dwell before navigating | 1500 ms | — |
| Feedback delay constant | 550 ms | *defined, currently unused* |

---

## 4. Components

### 4.1 AppButton — `lib/shared/widgets/app_button.dart`

Primary CTA. Two variants.

- **Size**: full width of its parent × **64** min height.
- **Radius**: 20.
- **Label**: 19 / 800, centred, ellipsis on overflow.
- **Icon**: optional, 24, placed left of the label with a **10** gap.
- Content is centred as a group (icon + label hug the middle).

| Variant | Fill | Label | Border |
|---|---|---|---|
| Filled (default) | `primary` `#63568F`, or an override colour | `onPrimary` `#FFFFFF` | none |
| Outlined | transparent | `primary`, or override | 2 px `primary`, or override |
| Disabled | Material default disabled treatment (~12% fill / 38% label) | | |

Override colours in use: `correct #00C853` (advance/continue), `coin #FFC107`
(hint).

### 4.2 LetterTile — `lib/shared/widgets/letter_tile.dart`

One letter square. Used both in answer slots and the tray.

- **Size**: square, caller-provided. Default 64. In practice:
  - Answer slot: **60**, or **46** when the word is longer than 7 letters.
  - Tray tile: **62**, or **54** when the tray holds more than 10 tiles.
- **Radius**: 16. **Letter**: 44% of tile size, weight 900, centred.

| State | Fill | Letter | Border |
|---|---|---|---|
| Idle | `primaryContainer` `#E8DEFF` | `onPrimaryContainer` `#4B3E76` | 1.5 px `outlineVariant` `#CAC4CF` |
| Spent (in tray) | `surfaceContainerHighest #E6E1E9 @35%` | `#4B3E76 @35%` | 1.5 px `outlineVariant` |
| Correct | `#00C853` | `#FFFFFF` | 2.5 px `#00C853` |
| Wrong | `#FF5252` | `#FFFFFF` | 2.5 px `#FF5252` |
| Empty slot | as Idle, no glyph | — | — |

Shadow on idle only (§3.3). Accessibility label is the letter, or
"empty slot".

### 4.3 StatChip — `lib/shared/widgets/stat_chip.dart`

Pill readout for score / level / best.

- **Padding**: 14 horizontal, 10 vertical. **Radius**: 999. Hugs content.
- **Fill**: tint @ **14%**. **Border**: 1.5 px tint @ **35%**.
- **Icon**: 20, tint. **Gap**: 7. **Value**: 16 / 800, tint.
- Default tint `primary`; commonly `coin #FFC107` for score/best.

### 4.4 LivesRow — `lib/shared/widgets/lives_row.dart`

- Three hearts (`livesPerRound = 3`), **26** each, 2 px horizontal padding
  either side (→ 4 px between hearts).
- Filled = `favorite` in `#FF5252`; empty = `favorite_border` in
  `outlineVariant #CAC4CF`.
- Accessibility label: "N of 3 lives left".

### 4.5 WordChip — `lib/shared/widgets/word_chip.dart`

Tappable word card for Word Order.

- **Min height**: 64. **Padding**: 18 h / 14 v. **Radius**: 18. Hugs content.
- **Fill**: accent @ **12%**. **Border**: 2 px accent.
- **Label**: 20 / 800 in `onSurface`.
- **Position badge** (once tapped): 28 × 28 circle filled with the accent,
  white numeral 14 / 900, then a **10** gap before the label.
- Accent is the category colour while untapped, `#00C853` once tapped.
- Tapped chips drop to **45% opacity** (whole layer) and stop responding.

### 4.6 WordImage — `lib/shared/widgets/word_image.dart`

The word's picture, with a placeholder that is the *normal* path today —
no artwork is bundled yet, so design against the placeholder.

- **Size**: square, default 168; **150** on the game screen.
- **Radius**: 24, contents clipped.
- **Real image**: fills the square, `cover`.
- **Placeholder**: 135° linear gradient (top-left → bottom-right) from the
  word's palette colour (§1.8) to that colour blended **24% toward black**.
  Inner padding 8% of size. Centred column:
  - Category icon, **28%** of size, `#FFFFFF`
  - Gap **5%** of size
  - Either the word in caps — **17%** of size, weight 900, letter-spacing 1.5,
    `#FFFFFF`, scaled to fit — or, when the word is the answer, a `?` at
    **24%** of size, weight 900, `#FFFFFF @70%`.

At 150 dp that means: icon 42, gap 7.5, word 25.5, `?` 36, padding 12.

### 4.7 GameHeader — `lib/features/game/widgets/game_header.dart`

- Row: LivesRow (left) ↔ step counter (right), space-between.
  Counter is 16 / 800, format `"3 / 5"`.
- Gap **12**.
- Progress bar: full width, **10** tall, radius 999, fill = category colour,
  track = category colour @ **18%**.

### 4.8 Card

Elevation 0, radius 24, fill `#FFFFFF` (light) / `#36343A` (dark). Inner
padding is set per use: 20 on the clue card and the result score card.

### 4.9 App bar

Small Material 3 app bar. Height **56**. Transparent background (the scaffold
shows through), no elevation, no surface tint. Title **centred**, 22 / 800,
`onSurface`. Actions sit at the right with 12 px trailing padding.

### 4.10 List rows (Settings)

`ListTile` / `SwitchListTile` / `RadioListTile` with a shared theme:
content padding 20 h / 6 v, min vertical padding 14 (→ rows ≈ 56–72 tall
depending on whether a sub-label is present). Leading/secondary icons at the
Material default 24. Dividers 1.2 px thick with 32 dp of total vertical space.

---

## 5. Screens

Nine screens. Every body is wrapped in a safe area and padded **20** unless
stated otherwise.

### 5.1 Splash — `SplashScreen`, route `/`

No app bar. Full-bleed background.

- **Background**: 135° linear gradient, `#7C4DFF` → `#FF4081`.
- Centred column (hugs content), the whole group scaling 0.7 → 1.0 over 700 ms
  `easeOutBack`:
  1. **Monogram tile** — 130 × 130, fill `#FFFFFF`, radius 36, shadow
     `#000000 @18%` blur 24 offset (0,10). Centred text "Aa", 56 / 900,
     `#7C4DFF`.
  2. Gap **28**
  3. **"Ned Word"** — 40 / 900, `#FFFFFF`, letter-spacing 1
  4. Gap **8**
  5. **"Play. Spell. Learn."** — 17 / 600, `#FFFFFF @70%`
- Auto-advances after 1500 ms: to Age Selection on first run, else to Home.

### 5.2 Age Selection — `AgeSelectionScreen`, route `/age`

- App bar title: "Who is playing?"
- Body column, cross-axis stretch:
  1. Caption "Pick an age group to set the word difficulty." — `bodyLarge`
     16/500, `onSurfaceVariant`, centred
  2. Gap **20**
  3. Scrolling list of 3 **age cards**, **14** between them

**Age card** (per §1.6 for colour/icon/label):
- Min height **108**, padding 20 h / 18 v, radius 24.
- Fill: level colour @ **10%**, or @ **22%** when selected.
- Border: 2 px level colour @ 35%, or **3 px** solid level colour when selected.
- Row: icon tile **64 × 64**, radius 20, filled with the level colour, holding
  a **34** white icon → gap **18** → column (title 24/900; gap 4; sub-label
  15/600 `onSurfaceVariant`) → trailing icon **30** in the level colour:
  `chevron_right`, or `check_circle` when selected.
- Tapping saves the level and goes to Home.

### 5.3 Home — `HomeScreen`, route `/home`

- App bar: title "Ned Word"; action `settings` icon at **28**.
- Body column, cross-axis stretch:
  1. Flexible spacer
  2. **Monogram tile** — 104 × 104, radius 30, 135° gradient `#7C4DFF` →
     `#FF4081`, centred "Aa" 44 / 900 `#FFFFFF`
  3. Gap **22**
  4. **"Ned Word"** — `displaySmall` 36 / 900, centred
  5. Gap **8**
  6. **"Play. Spell. Learn."** — `bodyLarge` 16 / 500, `onSurfaceVariant`,
     centred
  7. Gap **28**
  8. **Stat chip row** — centred wrap, 10 gap both axes:
     `flag` + "Level N" (primary tint) · `emoji_events` + "Best N"
     (`#FFC107`) · level icon + level label (level colour)
  9. Flexible spacer
  10. **Play** — filled AppButton, icon `play_arrow`
  11. Gap **12**
  12. **Settings** — outlined AppButton, icon `tune`
  13. Gap **8**

### 5.4 Category — `CategoryScreen`, route `/category`

Scrolling list, padding 20.

1. **"Pick a game"** — `titleMedium` 16 / 700
2. Gap **10**
3. **Mode row** — two equal-width cards, **12** apart
4. Gap **24**
5. **"Pick a topic"** — `titleMedium`
6. Gap **10**
7. Five **category cards**, **12** apart

**Mode card**: min height **120**, padding 14, radius 20. Fill transparent, or
`primary @16%` when selected. Border 1.5 px `outlineVariant`, or **3 px**
`primary` when selected. Centred column: icon **34** in `primary`; gap 8;
title 16/800; gap 2; sub-label 12/600 `onSurfaceVariant`. Both labels centred.

**Category card**: min height **92**, padding 18 h / 16 v, radius 24. Fill
category colour @ **12%**, border 2 px category colour @ **50%**. Row: icon
tile **58 × 58** radius 18 filled with the category colour holding a **30**
white icon → gap **16** → column (title 22/900; gap 2; meta "N words at this
level" 14/600 `onSurfaceVariant`) → trailing `play_circle_fill` **34** in the
category colour.

Tapping a category deals a fresh level and opens the selected game.

### 5.5 Word Scramble — `ScrambleScreen`, route `/scramble`

- App bar: title "Level N"; action = StatChip (`stars`, score, `#FFC107`) with
  12 px trailing padding.
- Scrolling body, padding 20:
  1. **GameHeader** (§4.7), progress = current word number / 5 — note it
     starts at 20%, not 0, because it counts the word you are on
  2. Gap **20**
  3. **WordImage** at **150**, `showWord: false` — shows the category icon and
     a `?`, never the answer. Flips to the spelled word once solved.
  4. Gap **10**
  5. **Listen** — text button, `volume_up` icon + "Listen"
  6. Gap **6**
  7. **Status line** — `titleMedium` 16/700, centred. "Tap the letters to spell
     the word" in `onSurfaceVariant`, or "Correct!" in `#00C853` when solved.
  8. Gap **18**
  9. **Answer slots** — centred wrap, 8 gap both axes, one LetterTile per
     letter (60, or 46 above 7 letters). Empty until filled; all tiles turn
     green when solved, red on a wrong guess.
  10. Gap **26**
  11. **Letter tray** — centred wrap, 10 gap both axes, one tile per letter
      (62, or 54 above 10 tiles). Tapped tiles render spent.
  12. Gap **26**
  13. **Actions** —
      - Unsolved: a row of two equal buttons, **12** apart — outlined "Clear"
        (`backspace`, disabled while nothing is picked) and filled "Hint -5"
        (`lightbulb`, `#FFC107`, disabled unless score ≥ 5).
      - Solved: one full-width filled button in `#00C853` — "Next word" or
        "Level complete!" on the last word, icon `arrow_forward`.
  14. On a wrong guess only: gap **14**, then "Try again" in `titleMedium`
      `#FF5252`.
- A finished level (won or lost) navigates to Result.
- Reached without a topic selected, the body is replaced by the empty state
  (§5.9).

### 5.6 Word Order — `OrderScreen`, route `/order`

Same chrome as Scramble.

1. **GameHeader**, progress = current set number / 4 (starts at 25%, not 0)
2. Gap **22**
3. `sort_by_alpha` icon, **46**, category colour
4. Gap **10**
5. **Prompt** — `titleLarge` 22/800, centred. "Tap these in alphabetical order",
   or "Nice work!" in `#00C853` when the set is solved.
6. Gap **22**
7. **Word chips** — centred wrap, **12** gap both axes, four WordChips (§4.5).
   Untapped: category-colour accent. Tapped: green accent, numbered badge,
   45% opacity.
8. Gap **28**
9. **Actions** — same two-button row as Scramble ("Clear" / "Hint -5"), or a
   single green "Next round" / "Level complete!" once solved.
10. On a wrong tap only: gap **14**, then "Wrong order - start this set again"
    in `titleMedium` `#FF5252`, centred.

### 5.7 Result — `ResultScreen`, route `/result`

- App bar: "Level complete!" or "Out of lives". **No back arrow.**
- Accent for the screen = `#00C853` on a win, `#FF5252` on a loss.
- Body column:
  1. Flexible spacer
  2. **Verdict badge** — 116 × 116 circle, fill accent @ **16%**, centred icon
     **62** in the accent: `emoji_events` on a win, `favorite_border` on a loss
  3. Gap **20**
  4. **Verdict** — `headlineMedium` 28 / 800: "Nice work!" or "So close!"
  5. Gap **6**
  6. **Detail** — `bodyLarge` 16/500, `onSurfaceVariant`, centred:
     "You finished level N." / "You ran out of lives on level N."
  7. Gap **22**
  8. **Score card** — Card, padding 20:
     - Score number — `displaySmall` **36 / 900** in the accent
     - "SCORE" — `labelLarge` 14 / 700, `onSurfaceVariant`, upper-case
     - Gap **16**
     - Centred wrap of three StatChips, 10 gap: best (`emoji_events`,
       `#FFC107`) · category (category icon + colour) · mode (mode icon,
       primary tint)
     - On a new record only: gap **14**, then "New personal best!" in
       `titleMedium` `#FFC107`
  9. Flexible spacer
  10. **Primary** — win: filled green "Continue" (`arrow_forward`) → Level
      Complete. Loss: filled "Play again" (`refresh`) → re-deals the same mode.
  11. Gap **12**
  12. **Back to home** — outlined, `home` icon
  13. Gap **8**
- With no result to show (e.g. a cold deep link) the body collapses to a
  centred "No game to show yet" in `titleLarge` + gap 20 + a "Back to home"
  button.

### 5.8 Level Complete — `LevelCompleteScreen`, route `/level-complete`

- App bar: "Level complete!". **No back arrow.**
- Body column, cross-axis stretch:
  1. Flexible spacer
  2. **`celebration` icon** — **104**, `#FFC107`, scaling 0.6 → 1.0 over
     600 ms `easeOutBack`
  3. Gap **22**
  4. **"Level N cleared!"** — `headlineMedium` 28 / 800, centred
  5. Gap **8**
  6. **"Level N+1 is unlocked. The words get a little trickier from here."** —
     `bodyLarge` 16/500, `onSurfaceVariant`, centred
  7. Gap **24**
  8. Centred wrap of StatChips, 10 gap: next level (`flag`) · best
     (`emoji_events`, `#FFC107`) · score (`stars`, `#00C853`)
  9. Flexible spacer
  10. **Keep playing** — filled green, `play_arrow`
  11. Gap **12**
  12. **Pick a topic** — outlined, `category`
  13. Gap **12**
  14. **Back to home** — outlined, `home`
  15. Gap **8**

### 5.9 Settings — `SettingsScreen`, route `/settings`

Scrolling list, padding 20.

1. **Music** — switch row, secondary icon `music_note`
2. **Sound effects** — switch row, secondary icon `volume_up`
3. Divider (32 total height)
4. **"Age group"** — section label, `titleMedium`, padding 16 h / 4 v
5. Three radio rows (one per level): title = level label, sub-label = level
   blurb, secondary = level icon tinted its level colour
6. Divider
7. **"Language"** — section label
8. Two radio rows: "English" (`en`), "Persian" (`fa`)
9. Divider
10. **Reset progress** — row, leading `restart_alt`, sub-label "Clears your
    level and best score". Opens a confirm dialog: title "Reset progress?",
    body "Your level and best score will be set back to the start.", actions
    "Cancel" (text) and "Reset" (filled).
11. Gap **12**
12. Centred footer "Ned Word - Play. Spell. Learn." — `bodySmall` 12 / 400,
    `onSurfaceVariant`

### 5.10 Empty game state — `EmptyGameNotice`

Shown in place of a game board when no topic is selected. Centred column,
padding 24: `travel_explore` icon **56** in `primary` → gap 14 → "Pick a topic
to start playing" in `titleLarge`, centred → gap 20 → filled "Pick a topic"
button (`category`).

---

## 6. Navigation

```
/            Splash ──first run──▶ /age ──▶ /home
               └──returning────────────────▶ /home
/home        ──▶ /category ──▶ /scramble | /order
             └──▶ /settings
/scramble    ──level ends──▶ /result
/order       ──level ends──▶ /result
/result      ──won──▶ /level-complete
             ──lost──▶ /scramble | /order   (replay)
             ──────▶ /home
/level-complete ──▶ /scramble | /order | /category | /home
```

Home → Category → Game are pushed (back works). Everything after a game ends
replaces the stack, which is why Result and Level Complete have no back arrow.

---

## 7. Gameplay numbers surfaced in the UI

| Rule | Value |
|---|---|
| Lives per level | 3 |
| Words per Scramble level | 5 |
| Sets per Order level | 4 (4 words each) |
| Points per word solved | +10 |
| Points per set ordered | +15 |
| Hint cost | −5 |
| Decoy letters in tray | 4, +1 every 3 levels, capped at +4 |

---

## 8. Caveats for whoever rebuilds this

1. **The scheme colours are generated.** Everything in §1.3/§1.4 comes out of
   Material 3's tonal-palette algorithm from the single seed `#7C4DFF`. Do not
   try to re-derive them, and do not assume `primary` looks like the seed — it
   resolves to the muted `#63568F`, which is deliberate M3 behaviour and is why
   the saturated brand accents exist alongside it.
2. **Word artwork does not exist yet.** Every `WordImage` renders the
   placeholder. 114 images and 114 audio clips are expected under
   `assets/images/words/` and `assets/audio/words/`; see the READMEs there for
   the exact filenames.
3. **Dark mode is generated, not designed.** It is a valid M3 dark scheme, but
   the brand accents are not re-toned for it, so saturated chips on the dark
   surface have not been contrast-checked.
4. **No responsive/tablet layout.** Everything is a single stretched column.
   Both game boards scroll vertically; the other screens rely on flexible
   spacers and will compress on short viewports.
5. **Spacing is not on a strict grid** (odd values like 7, 15, 17, 26 appear).
   Reproduce the numbers rather than rounding them to 8s, or the tiles and
   chips will not line up with the app.
6. **`headlineSmall` is styled in the theme but unused.** Ignore it unless you
   are adding a screen.
