# Ned Word 1.1 UI and gameplay

The implementation in `lib/core/theme/` and `lib/features/` is the source of truth. This specification describes the current game. Documentation and code comments are English. Persian meanings and learning hints are educational content inside the app.

## Visual direction

A cheerful fox with a turquoise scarf and coral book anchors the launcher icon and home branding. Cream surfaces carry vivid purple, pink, gold, orange, blue and green accents. The primary seed is `#7344D5`, the pink accent is `#EF5CA1` and the light scaffold is `#FFF8EE`. Topic cards have distinct colored rounded glyphs. The app uses Material 3 with bold headings, rounded cards, 20 dp page padding and 64 dp primary button targets. Noto Sans Arabic supplies local Persian glyphs.

Five shared four-column, six-row illustration sheets cover animals, objects, actions, food and travel. Numbers and colors render directly in Flutter. Pictures hide English answers until reveal. Shared decoded sheets and finite animations keep the asset and rendering cost bounded.

## Learning and navigation

First launch asks for Kids, Teens or Adults. The age selection chooses vocabulary complexity and can be changed in Settings. It is not a language proficiency assessment. Home shows saved level, best score and learned-word count, with entry points for the two original games, Challenge arcade, Word studio and Settings.

The original games use topic selection before their boards. Challenge arcade provides mode and topic selection together. Word studio provides picture cards with Listen, Reveal, I know this word and Next actions. Settings provides separate switches for background music and effects/pronunciation, age selection and a confirmed progress reset.

All seven topics are available in each age group. There are 162 words in total. Completed games advance the shared local level. Learned words, scores and preferences survive restart. There is no account, backend or timer.

## Game rules

All games start with 20 welcome points and three hearts. Welcome points are a per-game allowance, not a pre-earned high score. Spelling and ordering hints cost five points.

| Game | Activity | Reward |
| --- | --- | --- |
| Word Scramble | Spell up to five pictured words with letter tiles | 10 points per word |
| Word Order | Sort four sets of four words alphabetically | 15 points per set |
| Picture quest | Match a picture to an English choice | 10 points per answer |
| Sound detective | Tap Listen and identify the spoken word | 10 points per answer |
| Meaning match | Match a Persian meaning to an English choice | 10 points per answer |

Arcade wrong answers cost one heart and disable that wrong choice. The same choice cannot consume more hearts through repeated taps. Every third consecutive correct arcade answer earns an extra five points. A wrong answer resets the streak. Three lost hearts end the quest. A completed quest saves the score and advances the shared level.

| Arcade tier | Shared level | Target questions | Choices |
| --- | --- | --- | --- |
| Explorer | 1–3 | 5 | 3 for Kids, 4 otherwise |
| Builder | 4–7 | 7 | 4 |
| Champion | 8 and above | 10 | 4 |

Question counts are capped at the selected age/topic pool. Questions do not repeat within a quest. Distractors stay in the same pool. Spelling rounds are capped at the available age pool. Original ordering sets also stay within the selected age, with repetition permitted between sets. Spelling adds decoy letters as levels increase without switching to an older age pool.

## Motion and audio

New entrance fades and small vertical slides finish after 380 ms. Arcade question transitions take 250 ms, and score, progress and answer-state transitions take 300 ms. The new arcade and entrance widget honor system reduced-motion settings. Existing tile, splash and completion animations remain finite. No perpetual particle animation is required.

An original 16-second MP3 loop plays at 10% volume after a game start. A saved Background music switch controls it independently of effects and speech. App lifecycle handling stops music while backgrounded and resumes it when enabled. The Listen action explains muted or unavailable speech. Android pronunciation requires an installed English voice. Physical-device voice quality remains unverified.

See `PLAN.md` for the delivery checklist and `development-validation.md` for testing evidence and limitations.
