# Dumb Charades — UI/UX Specification

**Version:** 1.1  
**Product:** Dumb Charades  
**Company:** enjoy games  
**Design Direction:** Cinema / comic-book / colourful party-game style

---

## 1. UX Overview

### Product Experience Goal
Dumb Charades should feel fast, playful, colourful, and easy to use in a group setting. Users should be able to open the app, select game criteria, generate a movie, and start playing without confusion or unnecessary steps.

### UX Principles
- **Fast to play:** reduce setup friction and get users into the game quickly.
- **Group-friendly:** buttons, text, and timers should be large and readable.
- **Playful:** use comic-style visuals, bright colours, bold typography, and party-game energy.
- **Clear:** every screen should have one obvious primary action.
- **Forgiving:** users should be able to regenerate movies, change criteria, or return home easily.
- **Reliable:** missing posters or hints should not break the experience.

### Visual Theme
The app should use a bold comic-mobile-game style inspired by the provided references.

Design references:
- Orange-to-pink and blue-to-purple gradients
- Subtle dotted halftone background pattern
- Thick black outlines around all interactive cards and buttons
- Slanted comic title cards with drop shadows
- Circular sticker bubbles with short action words such as “GO!”, “POW!”, “BAM!”, and “ZIP!”
- Oversized, high-contrast CTA buttons with playful icon accents
- Energetic but readable typography with white highlights and dark shadow offsets

### Suggested Visual Language
- Full-screen gradient backdrop with a dotted texture layer
- White or light-grey content cards with thick black borders and soft corner radius
- Strong colour coding per action type:
  - Green for Start/Play
  - Blue for progression and informational actions
  - Purple for settings/theme selections
  - Red or orange for urgency highlights
- Slightly angled title text treatment with shadow for comic impact
- Circular progress dots to indicate setup steps
- Primary actions anchored at the bottom for thumb-friendly play
- Large tap targets for group use

---

## 2. App Navigation Map

```text
App Launch
  ↓
Splash Screen
  ↓
Home Screen
  ├── Start Game
  │     ↓
  │   Setup Step 1: Language
  │     ↓
  │   Setup Step 2: Era
  │     ↓
  │   Setup Step 3: Difficulty
  │     ↓
  │   Setup Step 4: Timer
  │     ↓
  │   Movie Reveal Screen (poster, timer, NEXT / START)
  │     ├── START → hide poster, run timer (same screen)
  │     ├── STOP or time up → reset timer, show poster, NEXT + START again
  │     ├── NEXT → new movie (same criteria)
  │     └── Back → Setup or Home
  │
  ├── How to Play
  │     ↓
  │   How to Play Screen
  │
  └── Settings
        ↓
      Settings Screen
```

---

## 3. Global UI Components

### Primary Button
Used for the most important action on each screen.

Examples:
- Start Game
- Next
- Let’s Go
- Start Timer
- Generate New Movie

Visual direction:
- Large rounded rectangle
- Bold label
- Comic-book outline
- Bright fill colour
- Slight shadow or pop effect

States:
- Default
- Pressed
- Disabled
- Loading, if required

### Secondary Button
Used for lower-priority actions.

Examples:
- How to Play
- Settings
- Change Criteria
- Home

Visual direction:
- Rounded rectangle or outlined button
- Clear but less visually dominant than primary button

### Chip / Selection Button
Used for language, decade, difficulty, and timer options.

Visual direction:
- Rounded comic-card style with thick black border
- Selected state should be very obvious with fill change and stronger shadow
- Unselected options should remain high contrast and easy to scan
- Default behaviour in setup wizard is one selection per step (single-select)

States:
- Unselected
- Selected
- Disabled, if needed

### Poster Card
Used on Movie Reveal screen.

Visual direction:
- Large poster image
- Rounded corners
- Drop shadow
- Fallback artwork if no poster is available

### Comic Feedback Banner
Used for moments like Time Up or successful generation.

Examples:
- “ACTION!”
- “TIME UP!”
- “NEW MOVIE!”

Visual direction:
- Comic burst shape
- Bold text
- High contrast

---

## 4. Screen Specifications

---

## Screen 1: Splash Screen

### Purpose
Show enjoy games branding briefly when the app launches.

### Entry Point
- User opens the app.

### Layout
- Full-screen comic/cinema-themed background.
- Centered enjoy games monkey logo.
- Optional app name underneath: Dumb Charades.
- Optional loading or playful animation.

### UI Elements
- enjoy games monkey logo
- App name, optional
- Background artwork or gradient

### User Actions
- No manual action required.

### Navigation
- Automatically navigates to Home Screen after a short delay.

### Behaviour Rules
- Splash should not delay users unnecessarily.
- Recommended duration: approximately 1–2 seconds.
- If assets are still loading, transition gracefully.

### Error States
- If logo asset fails to load, display app name text fallback.

---

## Screen 2: Home Screen

### Purpose
Main menu for the app.

### Entry Point
- After Splash Screen.
- After returning from game flow.
- After completing a round.

### Layout
- App title/logo near the top.
- Comic/cinema-themed background.
- Three large stacked buttons in the centre or lower half:
  - Start Game
  - How to Play
  - Settings
- Optional decorative cinema/comic elements.

### UI Elements
- App logo or title: Dumb Charades
- Primary button: Start Game
- Secondary button: How to Play
- Secondary button: Settings
- Optional tagline, for example: “Pick a movie. Act it out. No talking!”

### User Actions
- Tap Start Game.
- Tap How to Play.
- Tap Settings.

### Navigation
- Start Game → Setup Step 1: Language
- How to Play → How to Play Screen
- Settings → Settings Screen

### Empty States
Not applicable.

### Error States
Not applicable.

### UX Notes
- Start Game should be the most visually dominant action.
- Home Screen should feel fun and immediately understandable.

---

## Screen 3: How to Play Screen

### Purpose
Explain the game rules quickly and clearly.

### Entry Point
- Home Screen → How to Play

### Layout
- Screen title at top: How to Play
- Step-by-step instruction cards
- Back button
- Optional Start Game button at bottom

### UI Elements
- Header: How to Play
- Instruction steps:
  1. Choose your movie language.
  2. Choose the era.
  3. Choose the difficulty.
  4. Set the timer.
  5. Generate a movie.
  6. The acting player looks at the title and poster.
  7. Act it out without speaking.
  8. Your team guesses before time runs out.
- Primary button, optional: Start Game
- Secondary button: Back

### User Actions
- Read instructions.
- Tap Start Game, if shown.
- Tap Back.

### Navigation
- Back → Home Screen
- Start Game → Setup Step 1: Language

### UX Notes
- Keep copy short and scannable.
- Use icons or comic cards to make rules feel playful.
- Avoid long paragraphs.

---

## Screen 4: Settings Screen

### Purpose
Allow users to adjust simple app preferences.

### Entry Point
- Home Screen → Settings

### Layout
- Header at top: Settings
- Settings list or cards
- Back button

### UI Elements
Potential MVP settings:
- Sound toggle
- Vibration toggle
- Default timer duration, optional
- Theme preference, optional

### User Actions
- Toggle sound on/off.
- Toggle vibration on/off.
- Select default timer, if included.
- Return to Home Screen.

### Navigation
- Back → Home Screen

### Behaviour Rules
- Settings should save locally on the device.
- Settings should not require an account.

### UX Notes
- Keep settings minimal for MVP.
- Avoid making the user configure too much before playing.

---

## Screen 5: Setup Wizard (One Filter Per Screen)

### Purpose
Collect movie-generation criteria through a clear, guided step-by-step flow with one filter visible at a time.

### Entry Point
- Home Screen → Start Game

### Wizard Structure
- Step 1: Choose Language
- Step 2: Pick Era
- Step 3: Select Difficulty
- Step 4: Set Timer
- Then continue to Movie Reveal Screen

### Shared Layout Pattern (All Setup Steps)
- Top-left circular back icon button.
- Slanted title card (white panel with black border).
- Small circular sticker badge near title with playful action text.
- Four-dot progress indicator under title.
- Single white content panel with the current step options only.
- Bottom action row:
  - Back button, from Step 2 onward
  - Next button on Steps 1–3
  - Let’s Go button on Step 4

Recommended step header copy:
- Step 1: “CHOOSE LANGUAGE!”
- Step 2: “PICK ERA!”
- Step 3: “SELECT LEVEL!”
- Step 4: “SET TIMER!”

### Step 1: Choose Language
- Label: Language
- Options:
  - English
  - Hindi
  - Tamil
  - Telugu
  - Malayalam
- Selection type:
  - Required
  - Single-select
- Validation:
  - Next remains disabled until one language is selected.

### Step 2: Pick Era
- Label: Time Period
- Options:
  - 1980s
  - 1990s
  - 2000s
  - 2010s
  - 2020s
- Selection type:
  - Required
  - Single-select
- Validation:
  - Next remains disabled until one era is selected.

### Step 3: Select Difficulty
- Label: Difficulty
- Options:
  - Easy
  - Medium
  - Hard
- Selection type:
  - Required
  - Single-select
- Validation:
  - Next remains disabled until one difficulty is selected.

### Step 4: Set Timer
- Label: Timer
- Control:
  - Slider from 0 to 10 minutes.
  - Center display card shows selected value (for example, 3 MIN).
  - 0 equals No Time Limit.
- Selection type:
  - Required
  - Single value via slider
- Validation:
  - Let’s Go is enabled by default once step opens because slider has a default value.

### Primary Actions by Step
- Step 1: Next
- Step 2: Back, Next
- Step 3: Back, Next
- Step 4: Back, Let’s Go

### User Actions
- Move forward one step at a time using Next.
- Move backward without losing previous selections.
- Tap Let’s Go on the final step to generate a movie.

### Behaviour Rules
- Persist selections while navigating between wizard steps.
- Progress dots must reflect current step and completed steps.
- Only one filter section is visible per screen; no stacked multi-filter layout.
- On returning from Movie Reveal to Change Criteria, reopen wizard with prior selections prefilled.

### Error / Empty States
- If no matching movies exist:
  - Message: “No movies found for this combination. Try changing language, era, or difficulty.”
  - Action: Change Criteria (returns to Step 1 with previous values retained)

### UX Notes
- Keep options large and thumb-friendly for quick group play.
- Use a strong selected state (fill + border + shadow), not colour alone.
- Maintain consistent button positions across all steps to reduce cognitive load.

---

## Screen 6: Movie Reveal / Game Screen

### Purpose
Show the generated movie to the acting player, run the charades round inline, and allow the group to play again without leaving the screen.

### Entry Point
- Setup Step 4: Timer → Let’s Go
- Home → Start Game (after setup)

### Layout
- Top bar: back, “GAME ON!” title, timer badge.
- Movie poster card (poster or “ACT IT!” when round is active).
- Movie title bar.
- Action row: **NEXT!** and **START!** (before round); **STOP!** only (during round).
- Details card: difficulty and cast hints.
- **ACT NOW!** banner while a round is running.
- Optional decorative elements (e.g. clapperboard).

### UI Elements
- Poster image (hidden during active round)
- “ACT IT!” overlay when round is active
- Movie title
- Timer badge (countdown or ∞ for no limit)
- NEXT! button (hidden during active round)
- START! / STOP! button
- Difficulty chip
- Cast hint list (when available)
- ACT NOW! banner

### Reveal Behaviour
- Movie title and poster shown before the round starts.
- Tapping **START!** hides the poster, shows “ACT IT!”, starts the timer (if set), and shows **ACT NOW!**.
- Cast hints remain visible in the details card for the acting player.

### User Actions
- Tap **NEXT!** to load another movie (same criteria).
- Tap **START!** to begin acting.
- Tap **STOP!** to end the round early.
- Wait until the timer reaches zero (if a limit is set).
- Tap back to leave (Setup or previous screen).

### Business Rules
- **NEXT!** uses the same selected criteria; avoid the same movie twice in a row where possible.
- If no poster is available, show fallback artwork.
- Timer has Start and Stop only; no pause/resume for MVP.
- **When STOP is tapped or time runs out:** stay on this screen; poster returns, timer resets to the selected duration, **NEXT!** and **START!** appear again. **Do not navigate to a separate Round Complete screen.**
- If No Time Limit is selected, the timer badge shows no countdown; **STOP!** still ends the round and resets the UI.
- Optional haptic feedback when a round ends (if enabled in Settings).

### Round States (same screen)
1. **Ready** — poster visible, NEXT! + START! available
2. **Active** — poster hidden, ACT IT! + ACT NOW!, STOP! only
3. **Ready again** — after STOP or time up; same as Ready (same movie unless user taps NEXT!)

### Loading States
- Movie title should appear quickly.
- Poster may show a loading placeholder.

### Error States
- Poster fails: show fallback artwork.
- No replacement movie for NEXT!: keep current movie and show a friendly message.
- No movies for criteria: error state with Change Criteria / Home.

### UX Notes
- **START!** is the primary call-to-action before a round.
- **NEXT!** is secondary but easy to reach for a new title before starting.
- Groups should be able to chain multiple rounds on one movie or tap **NEXT!** between rounds without extra navigation.

---

## Screen 7: Round Complete Screen

**Removed from MVP.** Round end is handled on the Movie Reveal / Game Screen by resetting timer and restoring NEXT! / START! (see Screen 6).

---

## 5. Copy Guidelines

### Tone of Voice
The app should sound:
- Fun
- Friendly
- Simple
- Energetic
- Family-friendly

### Example Button Copy
- Start Game
- Next
- Let’s Go
- Generate Again
- Start Timer
- Stop
- Show Hint
- Change Criteria
- Back Home

### Example Feedback Copy
- “No movies found for this combination. Try changing language, era, or difficulty.”
- “No hints available for this movie.”
- “ACT IT!”
- “ACT NOW!”
- “Ready? Action!”
- Sticker microcopy options: “GO!”, “POW!”, “BOOM!”, “BAM!”, “ZIP!”

---

## 6. Accessibility Requirements

- Buttons should have large touch targets.
- Text should remain readable on small screens.
- Timer should be large and high contrast.
- Colour should not be the only indicator of selected state.
- Selected chips should use colour plus border, icon, or checkmark.
- App should support reasonable text scaling.
- Important buttons should have descriptive labels.

---

## 7. Responsive Design Notes

### Small Phones
- Stack content vertically.
- Keep primary action visible.
- Avoid vertical scroll within setup steps; show one filter panel per screen.

### Larger Phones
- Use larger poster cards and more spacing.
- Keep timer large and central.

### Tablets, Future Consideration
- Could use larger two-column layouts.
- Not required for MVP.

---

## 8. UI States Checklist

### Setup Wizard
- Step 1 loaded (language) with Next disabled
- Step 1 selection made with Next enabled
- Step 2 loaded (era) with Back and Next controls
- Step 3 loaded (difficulty) with Back and Next controls
- Step 4 loaded (timer) with Back and Let’s Go controls
- Let’s Go pressed with valid selections
- Return to wizard with saved selections
- No matching movie found

### Movie Reveal Screen
- Movie with poster
- Movie without poster
- Movie with cast hint
- Movie without cast hint
- Metadata loading
- Metadata failed
- Generate Again success
- Generate Again no alternative available

### Movie Reveal / Game Screen (timer inline)
- Ready (poster visible, NEXT + START)
- Active round (poster hidden, STOP only)
- Ready again after STOP or time up
- No time limit (badge shows ∞)
- Timer urgent state (< 30 seconds)

---

## 9. MVP Design Deliverables

The next design deliverables should be:

1. Low-fidelity wireframes for each screen.
2. High-fidelity visual design for each screen.
3. Colour palette.
4. Typography selection.
5. Button and chip component styles.
6. Poster fallback artwork.
7. Splash screen design.
8. App icon design.
9. Basic clickable prototype.

---

## 10. Notes for Flutter Implementation

- Use reusable components for buttons, chips, cards, and posters.
- Keep UI responsive with flexible layouts.
- Avoid hardcoding large amounts of logic into widgets.
- Setup wizard selections should be managed through shared state management.
- Movie generation logic should be separate from UI.
- Timer logic should be testable outside the widget tree.
- Poster loading should use caching where practical.
- Empty and error states should be designed as reusable components.
