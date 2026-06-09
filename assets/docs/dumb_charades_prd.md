# Dumb Charades — Product Requirements Document

**Version:** 2.0  
**Date:** 5 June 2026  
**Product:** Dumb Charades  
**Company:** enjoy games  

---

## 0. Implementation Status (as of June 2026)

The Flutter MVP is **built and playable** on iOS and Android. This section records what ships in the current codebase versus what remains planned.

### Shipped in the app
- Comic-book / party-game UI across Home, Setup Wizard, How to Play, Settings, Movie Reveal, Turn Summary, Scoreboard, and Game Over modals
- **go_router** navigation: Home → Setup Wizard → Movie Reveal; How to Play and Settings as sibling routes
- **Setup Wizard** (6 steps): Mode → Teams → Language → Era → Timer → Skips, with comic progress dots and validation
- Two game modes: **Classic** (UI label; analytics `1_vs_1`) and **Rolling**
- **1–5 teams** with colour-coded names and in-session scoreboard
- Bundled **`movies.json`** catalogue (~1,850 titles); offline generation with session-wide guessed-movie exclusion
- Movie Reveal / Game screen: hidden title until **START!**; inline timer; **GUESSED!**, **SKIP!**, **STOP!**; mode guide modal on first visit
- **Turn Summary** modal after every team turn (both modes); **Game Over** podium modal with final standings
- Cast clues shown in a details card when the movie is revealed (visible to the acting player only in practice)
- Sound (`time_up.mp3`) and haptic feedback; Settings for sound, vibration, and default timer
- **Google AdMob**: adaptive banner on all main screens; interstitial ads with frequency caps between turns
- **Analytics facade** (debug logging today; structured events ready for Firebase wiring)
- Native splash via **flutter_native_splash** (yellow + enjoy games cover art)

### Partially implemented / not wired
- In-app **SplashScreen** widget exists but the router currently opens **Home** directly (`initialLocation: '/home'`)
- **Firebase Analytics** and **Firebase Crashlytics** are specified and event names are implemented in code, but Firebase SDK packages are not yet added — events log to debug console only
- **Show Hint** toggle: cast is displayed automatically in the details card after reveal; there is no separate tap-to-reveal hint control
- Pre-timer **SKIP!** UI exists in code but the primary flow hides the movie until **START!**, so skips are used mainly **during** an active turn

### Tech stack (actual)
- Flutter / Dart, **StatefulWidget** screen state (not Riverpod)
- **go_router**, **shared_preferences**, **google_fonts**, **google_mobile_ads**, **audioplayers**
- Flat `lib/` layout: `app/`, `core/`, `models/`, `screens/`, `services/`, `widgets/`

---

## 1. Product Overview

### Product Name
Dumb Charades

### One-Sentence Summary
A mobile movie guessing game that helps groups quickly generate movie titles for charades based on language/category, decade, and timer duration.

### Product Description
Dumb Charades is a mobile charades-style movie guessing game designed for families, groups of friends, parties, and casual social gatherings. Instead of players manually thinking of movie titles for others to guess, the app generates random movie titles based on selected criteria such as language/category, release decade, and timer duration. Each movie still carries an Easy, Medium, or Hard difficulty label in the catalogue for display on the game screen, but users do not filter by difficulty during setup—all difficulty levels are included every time.

A player selects their preferred game settings—including one of two game modes and how many teams are playing—receives a random movie suggestion, and begins play on the Movie Reveal screen. The movie title stays **hidden** until the acting player taps **START!**, which reveals the title and begins the timer in one action. Behaviour depends on the selected mode:

- **Classic mode** (internal `oneVsOne`; formerly “1 vs 1” in early PRD drafts): Each team’s turn covers one movie within the timer period. The acting player taps **GUESSED!** after a correct guess (awards 1 point and ends the turn) or **STOP!** to end without scoring. **SKIP!** during an active turn loads another movie without scoring, subject to the per-turn skip limit. When time is up or the turn is stopped, a **Turn Summary** modal shows the result and updated session score; play passes to the next team. Teams rotate in order (**1–5 teams** supported).
- **Rolling mode:** During a team’s timed turn, the team tries to guess as many movies as possible. After each correct guess, the acting player taps **GUESSED!** to score and load a new movie without stopping the timer. If a title is too hard, the acting player may **SKIP!** to draw a new movie without counting it as guessed; the timer keeps running. Skipped titles are not shown on the turn summary. Skip usage is capped per turn by a limit chosen at setup (unlimited, or 0–10). Once the limit is reached, further skips cycle only through titles already skipped that turn. The app tracks how many movies were guessed and which titles were guessed; a **Turn Summary** lists guessed titles when the turn ends, and correct guesses are added to that team’s session score.

A **SCORES** button on the game screen opens a session scoreboard modal at any time. After any turn, players can tap **FINISH!** to view a **Game Over** podium with final standings.

The app is intended to make group movie charades faster, easier, and more fun by removing the friction of manually choosing movie titles while supporting both structured head-to-head play and fast-paced marathon rounds.

### Target Platforms
- iOS
- Android

### Product Type
Entertainment / Party Game / Movie Guessing Game

### Current Stage
MVP Development — core gameplay implemented; pre-launch polish and Firebase/AdMob production IDs pending

---

## 2. Problem Statement

### The Problem
When playing movie charades with friends or family, players often need to manually think of movie titles for others to guess. This can interrupt the flow of the game, create delays, and sometimes result in repeated, too-easy, too-hard, or unsuitable movie choices.

### Why This Problem Matters
The game is meant to be fast, fun, and social. When players spend too much time thinking of movie titles, the energy of the group can drop. A simple app that instantly generates suitable movie titles keeps the game moving and allows players to focus on acting, guessing, and enjoying the moment.

### Current Alternatives
- Manually thinking of movie titles
- Asking another player to choose a movie
- Searching online for movie lists
- Using generic charades apps
- Writing movie names on paper before playing

### Gaps in Existing Solutions
- Manual selection is slow and inconsistent
- Online lists are not always filtered by language or decade
- Generic charades apps may not focus specifically on movies
- Existing options may not work well for Indian or multilingual movie audiences
- Players may struggle to find movies that match the group’s preferences

---

## 3. Goals and Objectives

### Business Goals
- Launch a simple, polished MVP for iOS and Android.
- Validate whether families and friend groups enjoy using the app during social gatherings.
- Build a foundation that can later support more languages, movie databases, additional game modes, and premium content (ad-free option shipped as future enhancement; AdMob monetisation is live in MVP).

### User Goals
- Quickly generate movie titles for charades.
- Filter movie suggestions by language/category and decade.
- Avoid spending time manually thinking of movie names.
- Keep the group game moving smoothly.
- Start a timer and play immediately once a movie is selected.

### Product Goals
- Provide a fast and intuitive movie generation experience.
- Allow users to regenerate movie suggestions until they are happy with the choice.
- Offer enough filtering to make movie suggestions feel relevant to the group.
- Create a clean and fun interface suitable for casual group play.
- Keep the MVP simple and easy to use without requiring unnecessary setup.

### Non-Goals
- The MVP will not include AI-generated movie titles inside the user experience.
- The MVP will not require user accounts.
- The MVP will not include persistent leaderboards, cross-session win/loss records, or tournament brackets.
- The MVP will not include saved team profiles, roster management, or multi-device team sync. **In-session** team configuration (1–5 teams, custom names for the current game, session scoreboard, and Game Over podium) **is shipped**.
- The MVP will not include online multiplayer.
- The MVP will not require users to create their own movie database at launch.

---

## 4. Target Users

### Primary User Persona
Groups of friends who enjoy playing casual party games together and want a quick way to generate movie titles for charades.

### Secondary User Personas
- Families playing games at home, gatherings, holidays, or celebrations
- Movie-loving friend groups
- Indian or multilingual groups who want movie suggestions by language
- Party hosts looking for simple group entertainment
- Families or groups looking for kids/family-friendly movie options

### User Characteristics
- Usually playing in-person with a group
- Want a low-effort, quick-start game
- May have mixed movie knowledge across the group
- Prefer flexible filters so the game can match the group’s interests
- Likely to use the app casually rather than every day

### User Pain Points
- It is hard to think of suitable movie titles on the spot
- Players may accidentally choose movies that are too easy, too hard, or unfamiliar
- The game can slow down while people search or debate movie names
- Generic movie lists may not match the language or era the group wants
- Players may repeat the same familiar movies too often

### User Motivations
- Have fun with friends and family
- Keep the game moving quickly
- Make movie charades easier to organise
- Add variety to the movies used in the game
- Create funny and memorable group moments

---

## 5. Value Proposition

### Core Value Proposition
Dumb Charades makes movie charades faster and easier by instantly generating random movie titles that match the group’s chosen language/category, decade, and timer duration.

### Key Differentiators
- Movie-focused charades experience
- Filters for language/category and release decade
- Multi-select filtering for flexible gameplay
- **Skip** option if the player does not like the suggested movie (subject to per-turn skip limit)
- Two game modes: **Classic** (one movie per turn, 1 point per correct guess) and **Rolling** (marathon rounds with guessed-movie list)
- Built-in **in-session scoreboard** and **Game Over** podium (scores reset each new game session)
- Built-in countdown timer for gameplay
- Title-first game screen (large, readable movie name; no poster on the game page)
- Hidden-title anti-spoiler flow until acting player taps **START!**
- Cast clues in details card (language, decade, difficulty, actor names)
- Simple, group-friendly mobile experience
- Support for Indian and multilingual movie audiences

### Why Users Will Choose This App
Users will choose this app because it removes the awkward pause of thinking of movie names manually. It keeps the game flowing, adds variety, and allows the group to customise the type of movie they want to play with.

---

## 6. MVP Scope

### Must-Have Features
- Native splash screen (flutter_native_splash) with enjoy games branding
- Home screen with Start Game, How to Play, and Settings (comic-book visual style)
- **Setup Wizard** (6 steps): Mode → Teams → Language → Era → Timer → Skips
- Select game mode: **Classic** or **Rolling**
- Configure teams: select **1–5 teams** and optionally rename each team (defaults: Team 1, Team 2, …)
- Select one or more language/categories
- Optional multi-select decade filter
- Select timer duration via setup slider (0 = no limit, 1–10 minutes)
- Select skip limit per team turn via setup slider (unlimited, or 0–10)
- Generate a random movie title based on selected criteria
- **Movie hidden until START!** — acting player taps **START!** to reveal title and begin timer
- **SKIP!** during an active turn (both modes), subject to the per-turn skip limit
- **Classic:** One movie per team turn; **GUESSED!** awards 1 point and ends the turn; **STOP!** or **Time Up** ends without scoring (unless **GUESSED!** was tapped); **Turn Summary** modal after each turn
- **Rolling:** **GUESSED!** records a correct guess and loads the next movie; **SKIP!** loads another without scoring; **STOP!** or **Time Up** ends turn; **Turn Summary** lists guessed titles; guessed count added to session score
- Show active team’s turn before each round (e.g. “Team 1’s Turn!”) on the game screen
- Session scoreboard via **SCORES** button (modal)
- **Game Over** podium modal via **FINISH!** on turn summary
- Display movie title prominently on the game page (no poster)
- Show cast clues in details card when movie is revealed (language, decade, difficulty chips + cast list)
- Mode-specific **How to Play** guide modal on first Movie Reveal visit
- Start and stop timer; timer badge turns red and pulses under 30 seconds
- Reset timer when turn ends; remain on Movie Reveal screen
- Simple mobile-friendly navigation (go_router)
- Local bundled **`movies.json`** catalogue (~1,850 titles) as the single runtime source
- Session-wide exclusion of already-guessed movies from future picks (until pool exhausted)
- Sound effect on time up; haptic feedback on stop and time up
- Settings: sound, vibration, default timer duration
- Google AdMob banner ads (bottom of screen) and interstitial ads (frequency-capped between turns)
- Analytics event facade (Firebase wiring planned)

### Should-Have Features
- Clear How to Play screen (8 comic step cards + Start Game shortcut)
- Movie reveal screen with hidden-title anti-spoiler flow
- Ability to change criteria from error state or back navigation
- Time-up sound and haptic vibration
- Turn Summary and Game Over flow after each team turn
- Curated movie list/database for the first release (**~1,850 movies shipped**)
- Enhanced title typography (Bangers font, comic cards, ACT IT! / ACT NOW! banners)
- In-app SplashScreen route (optional; native splash covers cold start today)

### Could-Have Features
- Tap-to-reveal **Show Hint** for cast (currently cast shows automatically after reveal)
- Pre-timer **SKIP!** before first **START!** (UI scaffold exists; primary flow uses in-turn skip)
- Favourite or saved movies
- Recently used movies exclusion (session exclusion is implemented)
- Dark mode
- Custom timer presets in setup (slider replaces discrete chips; Settings retains full preset list)
- Additional hints such as genre or release year
- Optional movie poster on game page
- Firebase Analytics and Crashlytics (SDK integration)
- Ad-free purchase option

### Future Features
- Larger movie database across more languages
- Persistent match history and session leaderboards (scores and team names saved between app sessions)
- Custom team names and rosters saved between sessions
- Online multiplayer or remote party mode
- User-submitted movie titles
- Custom movie packs
- Difficulty filter reintroduced as optional setup step
- Difficulty calibration based on user feedback
- Paid premium packs
- App store localisation for different regions
- Integration with optional third-party movie databases (for catalogue authoring only)
- Remote catalogue updates using Supabase or Firebase

---

## 7. User Journey

### App Launch Journey
1. User launches the app.
2. Native splash (yellow background + enjoy games cover) displays briefly.
3. The user is taken to the **Home Screen** (in-app SplashScreen widget exists but is not the default route).
4. The Home Screen presents the main options:
   - **START GAME!**
   - **HOW TO PLAY!**
   - **SETTINGS!**
5. A banner ad appears at the bottom of the screen (AdMob).

### First-Time User Journey
1. User opens the app and lands on the Home Screen.
2. User may choose **How to Play** to read 8 comic step cards.
3. User taps **Start Game**.
4. **Setup Wizard** — step 1: select **Classic** or **Rolling** mode.
5. Step 2: configure teams (**1–5**, optional rename).
6. Step 3: select one or more movie languages/categories.
7. Step 4: optionally select one or more release decades.
8. Step 5: set timer via slider (0 = no limit, 1–10 minutes).
9. Step 6: set skip limit via slider (unlimited → 0–10).
10. App navigates to Movie Reveal and generates a random movie (Easy, Medium, and Hard titles are all eligible).
11. Mode guide modal explains controls for the selected mode; user taps **GOT IT!**
12. Movie title is **hidden** (“MOVIE HIDDEN — ONLY THE ACTOR SHOULD PEEK!”). User taps **START!** to reveal the title and begin the timer.
13. User acts out the movie silently while their team guesses.
    - **Classic:** **GUESSED!** scores 1 point and ends the turn; **SKIP!** swaps movie during the turn; **STOP!** ends without scoring.
    - **Rolling:** **GUESSED!** after each correct guess loads the next movie; **SKIP!** if stuck; timer keeps running.
14. Timer ends or user taps **STOP!**.
15. **Turn Summary** modal shows result, session points, and options: **NEXT TURN!**, **SCORES!**, **FINISH!**
16. Interstitial ad may show when advancing to the next turn (frequency-capped).
17. User continues turns, opens scoreboard, finishes with Game Over podium, or returns Home via back navigation.

### Returning User Journey
1. User opens the app and sees the branded banner/splash page.
2. User lands on the Home Screen.
3. User taps Start Game.
4. User chooses game criteria and generates a movie.
5. User starts the timer and plays a round.
6. User repeats the game flow as needed.

### Key User Flows

#### Start Game Flow
1. Home Screen → **START GAME!**
2. Setup Wizard Step 1: Game Mode (**Classic** | **Rolling**)
3. Step 2: Teams (**1–5**, rename)
4. Step 3: Language/Category (multi-select)
5. Step 4: Era / Decade (optional multi-select)
6. Step 5: Timer (slider 0–10 min)
7. Step 6: Skips (slider unlimited → 10)
8. Auto-generate movie → Movie Reveal
9. Mode guide modal → **GOT IT!**
10. **START!** → reveal title + start timer
11. **Classic:** **GUESSED!** / **SKIP!** / **STOP!** during turn
12. **Rolling:** **GUESSED!** / **SKIP!** / **STOP!** during turn; live guessed counter
13. Turn ends → **Turn Summary** modal
14. **NEXT TURN!** (optional interstitial ad) | **SCORES!** | **FINISH!** (Game Over podium) | Back → Home/Setup

#### Classic Mode Flow (detail)
1. Active team’s movie is generated (title hidden).
2. Acting player taps **START!** — title revealed, timer begins.
3. On correct guess: **GUESSED!** → +1 session point, turn ends, Turn Summary shown.
4. If stuck: **SKIP!** loads another movie (subject to skip limit); timer continues.
5. **STOP!** or **Time Up** → turn ends without points (unless **GUESSED!** already tapped).
6. Turn Summary → **NEXT TURN!** rotates to next team.

#### Rolling Mode Flow (detail)
1. Active team taps **START!** — first movie revealed, timer begins.
2. On each correct guess: **GUESSED!** → title added to turn list → new movie loads; timer continues.
3. If stuck: **SKIP!** → new movie without scoring; skip counts toward limit; pool-only after limit.
4. Timer keeps running until **STOP!** or **Time Up**.
5. Turn Summary shows total guessed, title list, session points.
6. Next team’s turn or **FINISH!**

#### How to Play Flow
1. Home Screen → How to Play
2. User reads simple game instructions
3. User returns to Home Screen or starts a game

#### Settings Flow
1. Home Screen → Settings
2. User views or changes app-level preferences
3. User returns to Home Screen

---

## 8. Functional Requirements

### Authentication and Account Management
Authentication is not required for the MVP. Users should be able to open the app and start playing without creating an account.

### Splash / Launch
- **Native splash** (flutter_native_splash): yellow `#FFEB3B` background + `assets/enjoy_game_cover.jpg`; configured for Android 12+.
- Optional in-app **SplashScreen** widget (comic gradient + branding) exists at `/splash` but is **not** the default route; router opens `/home` directly.
- Banner ad on Home and subsequent screens via **AdScaffold**.

### Home Screen
The Home Screen should include:
- Comic **DUMB CHARADES!** title card with entrance animation
- **START GAME!** button (primary green CTA)
- **HOW TO PLAY!** button
- **SETTINGS!** button
- Custom home background image (`assets/images/home_background.png`)
- Bottom banner ad

### Start Game Setup (Setup Wizard)
The Start Game flow is a **6-step wizard** with comic progress dots and slanted step titles:

| Step | Title | Content |
|------|-------|---------|
| 1 | CHOOSE MODE! | Classic vs Rolling chips with descriptions |
| 2 | PICK TEAMS! | 1–5 team count chips + renameable name fields |
| 3 | PICK LANGUAGE! | Multi-select language/category chips |
| 4 | PICK ERA! | Multi-select decade chips (optional) |
| 5 | SET TIMER! | Slider 0–10 minutes (`0` = No Limit) |
| 6 | SET SKIPS! | Slider unlimited → 10 skips per turn |

- **NEXT!** / **BACK!** navigation; **LET'S GO!** on final step completes setup and navigates to Movie Reveal.
- Validation: at least one language required; all team names non-empty.
- Default timer comes from Settings (default 2 minutes).
- Completing setup fires `game_setup_completed` analytics event.

Difficulty is not a setup step. Movie generation always draws from Easy, Medium, and Hard titles that match the selected language/category and decade filters.

### Game Modes

The MVP supports two game modes. Mode selection is required and single-select. UI labels differ from internal/analytics names:

| UI label | Internal enum | Analytics value |
|----------|---------------|-----------------|
| Classic | `GameMode.oneVsOne` | `1_vs_1` |
| Rolling | `GameMode.rolling` | `rolling` |

#### Mode 1: Classic (oneVsOne)
**Purpose:** Structured play where each team gets one movie per turn within the timer period, with session scoring.

**Rules:**
- A **turn** runs from **START!** (reveal + timer begin) until **STOP!**, **Time Up**, or **GUESSED!**.
- During a turn, only **one movie** scores. **GUESSED!** awards **1 point**, marks the movie as guessed for the session, and ends the turn immediately.
- **SKIP!** during an active turn loads another movie without scoring, subject to the per-turn skip limit (same pool rules as Rolling).
- **STOP!** or **Time Up** without **GUESSED!** ends the turn with **0 points** for that turn.
- After each turn, a **Turn Summary** modal shows result and updated session score.
- Teams rotate via **NEXT TURN!** on the Turn Summary.

**End of turn:**
- Timer resets; game page returns to idle (hidden movie for next load).
- Turn Summary → **NEXT TURN!** | **SCORES!** | **FINISH!**

#### Mode 2: Rolling
**Purpose:** Fast-paced play where a team guesses as many movies as possible within one timed turn.

**Rules:**
- A **turn** runs from **START!** until **STOP!** or **Time Up**.
- While the timer is running, **GUESSED!**:
  1. Records the current movie title in the turn’s guessed list.
  2. Adds 1 to the live guessed count (each guess = 1 session point at turn end).
  3. Generates and displays a new movie **without** stopping the timer.
- **SKIP!** during an active turn loads another movie without scoring; timer continues; skip limit and pool rules apply.
- Movies already surfaced in the current turn (guessed or skipped) are excluded from fresh catalogue draws.
- Session-wide: movies marked guessed in any prior turn are excluded from future random picks until the catalogue pool for those filters is exhausted.

**During turn UI:**
- Live counter (e.g. “3 GUESSED — KEEP GOING!”).
- **GUESSED!**, **SKIP!**, **STOP!** buttons while timer active.
- Skips remaining or **SKIP POOL ONLY** when limit reached.

**End of turn:**
- **Turn Summary** modal: total guessed, title list, session points.
- **NEXT TURN!** | **SCORES!** | **FINISH!**

**Regenerate vs in-turn actions:**
| Action | When | Effect |
|--------|------|--------|
| SKIP! (in-turn) | During active timer (both modes) | Load new movie; not scored; counts toward skip limit; pool-only after limit |
| GUESSED! | During active timer | **Classic:** +1 point, end turn. **Rolling:** add to list, load next movie, timer continues |
| STOP! | During active timer | End turn; show Turn Summary |
| NEXT TURN! | Turn Summary | Advance team, load new hidden movie, optional interstitial ad |

### Filter Selection Rules
- Language/category is required.
- User must select at least one language/category to play.
- Language/category should support multi-select.
- Decade should support multi-select and is optional.
- If no decade is selected, the app should behave as if all decades are selected.
- If at least one decade is selected, unselected decades are excluded.
- Difficulty is **not** user-configurable in setup. The app always includes Easy, Medium, and Hard movies when generating titles.
- Timer duration should be a single-select option.
- Skip limit should be a single-select option per team turn.

### Skip Limit (per team turn)
- **Unlimited** (default): no cap on skips; new movies are always drawn from the catalogue (subject to same-turn exclusion rules).
- **0–10**: maximum number of skips that draw a **new** title from the catalogue during one team turn.
- Skip limit applies across the full team turn: pre-timer **Skip** actions and in-turn **Skip** actions (Rolling) share the same counter.
- Each skip stores the rejected title in an in-memory **skip pool** for that turn.
- While under the limit: the next skip draws a random movie from the catalogue matching language/decade filters, excluding titles already seen that turn.
- When the limit is reached: further skips draw only from the skip pool (excluding the current title), cycling through previously skipped titles.
- If skip limit is **0**, the **Skip** control is disabled for that turn.
- Skip state (count + pool) resets when the team turn ends or a fresh movie load begins for the next team.

### Language/Category Options for MVP
- English
- Hindi
- Tamil
- Telugu
- Malayalam
- Disney/Kids

Notes:
- Disney/Kids should be treated as a child-friendly movie category rather than a spoken language.
- English should include UK and global English-language films, not only Hollywood films.
- Disney/Kids should include broader child-friendly and family movies, not only Disney movies.
- Indian language categories may include original films, remakes, and dubbed films.

### Decade Options for MVP
- 1980s
- 1990s
- 2000s
- 2010s
- 2020s

The decade filter should be strict when selected. Movies outside the selected decade or decades should be excluded.

### Difficulty (catalogue metadata — not a setup filter)
Each movie in the catalogue is tagged Easy, Medium, or Hard. These labels are shown on the game screen after a movie is generated but are **not** selectable during setup.

Difficulty values for MVP:
- Easy
- Medium
- Hard

### Difficulty Classification Rules
Difficulty should be based on a combination of:
- Popularity: how widely known the movie is
- Recognisability: how likely the average player is to recognise the title, characters, scenes, songs, or cultural references
- Actability: how easy it is to act out the movie without speaking

Easy movies should generally be highly popular, widely recognisable, and easy to act out.

Medium movies should generally be reasonably well-known but may require more movie knowledge, more specific acting, or familiarity with the language/category.

Hard movies should generally be less mainstream, older, niche, more subtle, or harder to act out without speaking.

Difficulty should be assigned manually in the curated movie catalogue (no automated scoring from external services).

### Timer Duration Options for MVP

**Setup Wizard:** slider from **0 to 10 minutes** (`0` = No Time Limit). Values map to seconds internally (`minutes × 60`).

**Settings screen:** full preset dropdown retained for default timer preference:
- No time limit
- 30 seconds
- 1 minute
- 2 minutes (default)
- 3 minutes
- 5 minutes
- 10 minutes

The setup wizard slider and Settings default are independent: Settings controls the initial slider position when starting a new game.

### Movie Data Strategy
The MVP uses **internal catalogue–only** movie data:

- All titles, gameplay metadata (language/category, decade, difficulty), and **cast hints** are stored in the bundled **`assets/data/movies.json`** file (~1,850 movies at launch).
- Per-language source files (`english_films.json`, `hindi_films.json`, etc.) exist for authoring; runtime loads the consolidated `movies.json` only.
- **No TMDb, OMDb, or other third-party movie API** is called at runtime.
- **Session exclusion:** movies marked **GUESSED!** during a game session are excluded from future random picks until no other candidates remain for the selected filters.

Authors may use any tooling *offline* to research or draft catalogue entries before publishing a new bundle; that process is documentation or operations only, not part of in-app behaviour.

Benefits include simpler privacy/compliance posture, predictable offline behaviour, and no rate limits or key management for external movie metadata at runtime.

The game page remains poster-free; catalogue `poster_url` fields are parsed but not displayed.

### Curated Movie List
The curated movie list should contain everything required for gameplay and optional hints—no supplementary network fetch.

Recommended fields:
- Internal movie ID
- Movie title
- Language/category
- Release year
- Decade
- Difficulty level
- Difficulty reason, optional
- Child-friendly flag, where relevant
- Alternative titles/spellings, if needed (for authoring or QA)
- Cast hints, optional — plain text authored in catalogue (revealed via Show Hint in app)

Removed from MVP runtime reliance (omit or unused):
- ~~External movie API IDs~~
- ~~Runtime poster fetching or poster URLs~~ (not shown on game page; optional archival field only if needed internally)

### No external movie API (MVP runtime)
For the avoidance of doubt:

- The **Flutter app** must not integrate HTTP clients whose purpose is fetching movie metadata from TMDb, OMDb, IMDb, or similar providers for gameplay.
- **Cast hints** must be readable directly from JSON (or bundled assets)—not stitched together from live API responses at play time.

If the product direction changes later, restoration of optional remote enrichment belongs in Future Features after a deliberate scope review.

### Movie Generation
- The app should generate a random movie title based on the selected language/category and decade (all difficulty levels included).
- Generation reads **only** the bundled curated catalogue.
- **Cast hints**, when present on a row, load from catalogue data; **Show Hint** reveals that text. If absent, hint UI behaves as unavailable.
- If no matching movie is available for a selected combination, the app should show a friendly message and allow the user to change criteria.
- The user should be able to regenerate a new movie using the same criteria.
- Regeneration should avoid immediately repeating the same movie where possible.

### Game Page Layout (Movie Reveal / Game Screen)
The game page does **not** display movie posters. Visual focus is on the movie title and core controls.

**Layout principles (shipped):**
- **Hidden title state** before **START!**: “MOVIE HIDDEN — ONLY THE ACTOR SHOULD PEEK!”
- **Movie title** is the primary hero element after reveal: Bangers font, FittedBox scaling, comic white card
- **ACT IT!** gradient banner inside title card during active turn; **ACT NOW!** banner below scroll content
- Timer badge top-right; turns red and pulses under 30 seconds
- Details card below title: language / decade / difficulty chips + cast list (when available)
- Team turn banner, mode strip, SCORES chip, skip counter
- Action buttons: **START!**, **GUESSED!**, **SKIP!**, **STOP!**
- Bottom banner ad via AdScaffold
- No poster image or fallback artwork on this screen

### Hints
Cast hints are **bundled catalogue data** displayed to the acting player after the movie is revealed.

**Current implementation:**
- When the acting player taps **START!**, the movie title and a **details card** appear showing language, decade, and difficulty chips.
- If the movie row includes cast data (`cast_hints` or `cast` in JSON), actor names are listed under **CAST:** automatically.
- There is **no separate Show Hint toggle** — cast is visible immediately upon reveal (intended for the acting player who holds the phone away from guessers).

**Future option:** add tap-to-reveal **Show Hint** if product direction prefers hiding cast until requested.

### Movie Selection
- A random movie is generated when Movie Reveal loads and after each **NEXT TURN!**.
- The movie title is **hidden** until **START!** (“MOVIE HIDDEN — ONLY THE ACTOR SHOULD PEEK!”).
- **START!** reveals the title and begins the timer in one action.
- **SKIP!** during an active turn loads another movie, subject to the per-turn skip limit.
- Back navigation stops an active timer and returns to the previous screen.

### Timer Gameplay (inline on Movie Reveal screen)
- Countdown shown in top-right **timer badge**; shows **∞** when no time limit.
- Badge turns **red** and **pulses** when under 30 seconds remaining.
- Movie title remains visible during the turn with **ACT IT!** banner in the title card and **ACT NOW!** banner below.
- Timer controls: **START!** (reveal + begin), **STOP!** (end turn). No pause/resume.
- **Classic:** **GUESSED!** ends turn with +1 point; **SKIP!** swaps movie during turn.
- **Rolling:** **GUESSED!** scores and loads next; **SKIP!** swaps without scoring.
- Turn end triggers time-up **sound** (`assets/sounds/time_up.mp3`) and **double haptic** when timer expires; single haptic on manual stop.
- Both modes show **Turn Summary** modal on turn end.

### Session Scoring
- Each team accumulates points for correct guesses during the session (`List<int>` in memory).
- **Classic:** 1 point per **GUESSED!** turn.
- **Rolling:** 1 point per movie in the guessed list at turn end.
- **SCORES** button opens a modal scoreboard; active team highlighted between turns.
- **FINISH!** on Turn Summary opens **Game Over** podium (1st/2nd/3rd place, tie handling, team colours).

### Profile and Settings
No user profile is required for the MVP.

Settings (persisted via **shared_preferences**):
- **Sound Effects** — in-game clicks and time-up audio
- **Vibration** — haptic feedback for actions and timers
- **Default Timer** — dropdown of full timer presets; applied to new setup sessions

Note: `ads_enabled` preference exists in SettingsService but is not exposed in the Settings UI (ads on by default).

### Notifications
Push notifications are not required for the MVP.

### Monetisation (Ads)
**Google AdMob** is integrated in the MVP:

| Ad type | Placement | Notes |
|---------|-----------|-------|
| Adaptive banner | Bottom of all main screens (`AdScaffold`) | Test IDs in debug; production IDs via `AdConstants` |
| Interstitial | After **NEXT TURN!** on Turn Summary | Frequency cap: every 2 turns **or** 5 min session time; min 90 s between interstitials |

- Debug builds use Google official test ad unit IDs automatically.
- Production App IDs and unit IDs must be configured in `AdConstants` before store release.
- `SettingsService.adsEnabled` allows disabling ads programmatically (no UI toggle yet).

Future monetisation: ad-free purchase, premium movie packs.

### Admin or Back Office Requirements
A full admin panel is not required for the MVP.

However, the movie database should be structured in a way that allows movies to be added, edited, or removed easily during development.

---

## 9. AI Features

### AI Use Cases Inside the App
AI will not be part of the user-facing app experience for the MVP.

The app will use AI only during the development process to help with planning, product requirements, design exploration, coding, testing, and documentation.

### AI Inputs
Not applicable for the user-facing MVP.

### AI Outputs
Not applicable for the user-facing MVP.

### AI Limitations and Guardrails
- The app should not depend on AI to generate movie titles at runtime.
- Movie suggestions should come from a structured movie database or curated list.
- AI-generated development work must be reviewed before being added to the codebase.
- AI should not invent movie metadata without validation.

### Human Review Requirements
- Movie titles, languages, release decades, and difficulty levels should be reviewed for accuracy.
- Any AI-assisted code should be checked for quality, security, maintainability, and correctness.

---

## 10. Data Requirements

### Data to Store
The MVP should store a structured movie catalogue that supports filtering and gameplay.

Recommended movie data fields:
- id
- title
- language_or_category
- release_year
- decade
- difficulty
- difficulty_reason, optional
- is_kids_friendly
- cast_hints, optional (bundled editorial text only)
- genre, optional
- created_at
- updated_at

### User Data
The MVP does not require user accounts, so user data storage should be minimal.

Potential local-only preferences:
- Sound setting
- Vibration setting
- Default timer duration
- Theme preference, if supported

### Content Data
Content data includes:
- Movie titles
- Language/category
- Release year/decade
- Difficulty level
- Cast hint text authored in catalogue (plain text strings)

### Analytics Data
**Implementation:** `AnalyticsService` facade logs structured events to debug console. Firebase SDK integration is planned; event names and parameters are defined and called throughout the app.

Implemented events include:
- `app_opened`, `home_viewed`, `how_to_play_viewed`, `start_game_from_howto`
- `game_setup_completed` (game_mode, team_count, languages, decades, timer, skip_limit)
- `movie_generated`, `movie_revealed`, `movie_regenerated`, `no_movie_found`
- `mode_guide_viewed`, `timer_started`, `round_completed`
- `one_vs_one_guessed`, `rolling_movie_guessed`, `rolling_movie_skipped`, `rolling_turn_completed`
- `turn_summary_viewed`, `game_finished`
- `ad_interstitial_shown`, `ad_failed`

Most events include `session_id` where applicable.

### Data Retention
- Local user preferences can remain stored on the device until the app is deleted or settings are reset.
- Movie catalogue data should be version-controlled and updateable.
- Analytics data retention should follow Firebase settings and privacy requirements.

---

## 11. Non-Functional Requirements

### Performance
- App should launch quickly.
- Movie generation should feel instant.
- Timer should run smoothly without lag.
- Game page must not depend on image loading; title renders from local catalogue immediately.
- The app should remain responsive on mid-range iOS and Android devices.

### Security
- No account system is required for the MVP.
- Do not collect unnecessary personal data.
- Do not store sensitive user information.
- The MVP does **not** ship third-party movie-database API keys—there is nothing to expose for gameplay metadata fetch.
- For any future integrations that introduce secrets (Firebase config, analytics tokens, hosted catalogue auth), keys and configuration should not be committed to source control.
- If a key must remain private, route access through environment configuration or a backend proxy—not hardcoded literals in the repo.

### Privacy
- Analytics should avoid personal identifiers.
- The app should not collect names, contacts, precise location, or sensitive information.
- Privacy disclosures should accurately describe Firebase Analytics and Firebase Crashlytics.

### Accessibility
- Text, buttons, and timers should be readable at a glance.
- UI should support reasonable text scaling.
- Buttons should have large touch targets.
- Important actions should be clearly labelled.
- Colour should not be the only way to communicate important state.

### Reliability
- The app should not crash if optional metadata fails to load.
- The app should not crash if metadata is unavailable.
- The core movie generation flow should work offline if using the bundled catalogue.
- Timer behaviour should be tested when the app is backgrounded or resumed.

### Scalability
- The app should be structured so that new languages, categories, movies, and features can be added later.
- The movie catalogue should be easy to migrate from local JSON to Supabase or Firebase later.
- The codebase should use clean separation between UI, state, domain logic, and data access.

---

## 12. Analytics and Success Metrics

### North Star Metric
Completed game rounds.

A completed game round means a user generated a movie, started the timer or no-time-limit round, and either reached the Time Up state or manually stopped the round.

This is the best core success metric because the app’s main purpose is to help groups actually play movie charades.

### MVP Success Definition
The MVP should be considered successful if users can easily move from opening the app to completing at least one round without confusion or friction.

Key signs of success:
- Users tap Start Game after opening the app.
- Users generate movies successfully.
- Users start the timer after seeing a movie.
- Users complete rounds.
- Users play multiple rounds in a session.
- Users return to the app for future group settings.

### Activation Metrics
Recommended events:
- app_opened
- splash_completed
- home_viewed
- start_game_tapped
- how_to_play_opened
- settings_opened
- game_setup_completed
- movie_generated_first_time

Key activation questions:
- Do users tap Start Game after opening the app?
- Do users complete the setup flow?
- Do users understand what to do without needing instructions?

### Engagement Metrics
Recommended events:
- movie_generated
- movie_regenerated
- hint_viewed
- timer_started
- turn_completed
- game_mode_selected
- rolling_movie_guessed
- rolling_movie_skipped
- rolling_turn_summary_viewed
- play_again_tapped
- change_criteria_tapped
- home_returned_after_round

Key engagement questions:
- How many movies are generated per session?
- How often do users regenerate before accepting a movie?
- How often do users view hints?
- How many turns are completed per session?
- Which game mode is used more often?
- In Rolling mode, what is the average movies guessed per turn?
- How often is **Skip** used per Rolling turn?
- Which skip limits are chosen most often at setup?
- How often do players reach the skip pool-only state?
- Which language/category is used most often?
- Which decade is used most often?
- Which difficulty levels appear most often in generated movies?

### Retention Metrics
Recommended metrics:
- Day 1 retention
- Day 7 retention
- Repeat sessions per user/device
- Average rounds per returning session

MVP note: because this is a casual party game, retention may naturally be event-based rather than daily. Weekly or occasional repeat usage may still indicate success.

### Content Quality Metrics
Recommended events/properties:
- movie_generated with language/category, decade, difficulty, and movie ID
- movie_regenerated with previous movie ID and criteria
- timer_started with movie ID
- hint_viewed with movie ID
- no_movie_found with selected criteria

Key content quality questions:
- Are users regenerating too often for certain categories?
- Are some language/decade combinations underpopulated?
- Are users starting the timer after seeing the generated movie?
- Are hints being used more often for hard movies?
- Are there frequent no-movie-found cases?

### Drop-Off Metrics
Important drop-off points:
- App opened but Start Game not tapped
- Start Game opened but setup not completed
- Movie generated but timer not started
- Timer started but round not completed
- Round ended but user did not start another round (analytics only; no blocking UI)

### Revenue Metrics
Revenue metrics are not required for the MVP unless monetisation is added.

Potential future revenue metrics:
- Premium movie pack purchases
- Ad-free upgrades
- Subscription conversions
- Ad impressions, if ads are introduced

### Suggested Analytics Event Properties
Most events should include useful non-personal properties where relevant:
- language_or_category
- decade
- difficulty — on `game_setup_completed`, always log `all` (no user filter); on movie events, log the generated movie’s Easy/Medium/Hard label
- timer_duration
- skip_limit — on `game_setup_completed`, log `unlimited` or `0`–`10`; on skip events, log `skips_used` and `from_skipped_pool` where relevant
- movie_id
- has_hint
- metadata_source
- session_id

### Analytics Privacy Requirements
- Do not collect unnecessary personal data.
- Avoid collecting names, contacts, precise location, or sensitive information.
- Analytics should focus on gameplay behaviour and app performance.
- If analytics tools are used, the app should include appropriate privacy disclosures.

---

## 13. UX and UI Requirements

### Design Principles
- Fast to start: users should be able to begin a game in as few taps as possible.
- Fun and social: the interface should feel playful, energetic, and suitable for group settings.
- Clear and simple: users should immediately understand what to tap next.
- Low friction: no account creation, complicated setup, or unnecessary steps in the MVP.
- Accessible: text, buttons, and timers should be readable when the phone is viewed by a group.
- Reliable: if cast hint data is unavailable, the game should still work with the title alone.
- Title-first: the game page prioritises readability of the movie name over decorative imagery.

### Brand Personality
The app should feel:
- Fun
- Friendly
- Energetic
- Family-friendly
- Modern
- Colourful
- Comic-book inspired
- Cinema-themed
- Party-game style
- Playful without feeling childish, except where specifically relevant to the Disney/Kids category

### Branding Direction
- App name: Dumb Charades
- Game company name: enjoy games
- Game company logo: monkey logo, already created and to be added later
- Visual theme: cinema/comic-book style inspired by bright comic panels, action bursts, film clapperboards, bold outlines, and playful party-game visuals
- UI direction: colourful buttons, expressive typography, comic-style cards, energetic transitions, and fun visual feedback

### Navigation Structure
The MVP uses **go_router** with this structure:
1. Home Screen (`/home`) — initial route
2. Setup Wizard (`/setup`) — receives optional `GameSettings` for re-entry
3. Movie Reveal / Game Screen (`/movie-reveal`) — receives `GameSettings`
4. How to Play Screen (`/howto`)
5. Settings Screen (`/settings`)
6. Splash Screen widget exists but is not registered in the router

All main screens wrap content in **AdScaffold** (body + bottom banner ad).

### Key Screens

#### 1. Splash / Launch Screen
Purpose: Brand the app on cold start.

**Native splash (shipped):** flutter_native_splash with yellow background and enjoy games cover image.

**In-app SplashScreen (optional):** Comic gradient, app name, 1.5 s auto-navigate to Home — not wired as default route.

#### 2. Home Screen
Purpose: Main menu.

UI elements (shipped):
- Animated **DUMB CHARADES!** comic title card
- **START GAME!** (green), **HOW TO PLAY!** (blue), **SETTINGS!** (purple) comic buttons
- Custom background image
- Bottom banner ad

#### 3. How to Play Screen
Purpose: Explain rules in under one minute.

UI elements (shipped):
- 8 numbered comic step cards with emoji accents
- Footer banner: “HAVE FUN — IT'S DUMB CHARADES, NOT A FILM EXAM!”
- **BACK!** and **START GAME!** buttons

Copy references **Classic Mode** and **Rolling**; notes filters apply to both modes.

#### 4. Settings Screen
Purpose: App preferences.

UI elements (shipped):
- **SETTINGS!** comic title card
- Sound Effects toggle
- Vibration toggle
- Default Timer dropdown (full preset list)
- **BACK!** button

Not in Settings UI: theme, ads toggle (code support exists for ads only).

#### 5. Setup Wizard Screen
Purpose: Configure game criteria across 6 steps.

UI elements (shipped):
- Comic gradient + dot pattern background
- Step progress dots (6 steps)
- Slanted step title cards (CHOOSE MODE!, PICK TEAMS!, etc.)
- Mode chips, team count chips (1–5), language/era multi-select chips
- Timer slider (0–10 min) with ZAP! sticker
- Skip limit slider (unlimited → 10) with SKIP! sticker
- **BACK!** / **NEXT!** / **LET'S GO!** navigation
- Bottom banner ad

Validation: language required; team names non-empty.

#### 6. Movie Reveal / Game Screen
Purpose: Hidden-title reveal, inline timer, scoring actions. **No poster.**

UI elements (shipped):
- **GAME ON!** top bar with back button and timer badge
- Active team turn banner (“TEAM X'S TURN!”)
- Mode strip: **CLASSIC MODE** / **ROLLING MODE** + **SCORES** chip
- Title hero card: hidden state → revealed title with **ACT IT!** during turn
- Details card: language / decade / difficulty chips + cast list
- Skip counter: “N SKIPS LEFT” or “SKIP POOL ONLY”
- **START!**, **GUESSED!**, **SKIP!**, **STOP!** comic action buttons
- **ACT NOW!** bottom banner during active turn
- Rolling progress: “N GUESSED — KEEP GOING!”
- Decorative clapper emoji animation
- Mode guide modal on first visit
- Bottom banner ad

User actions:
- **START!** — reveal title + start timer
- **GUESSED!** — score (Classic: end turn; Rolling: next movie)
- **SKIP!** — swap movie during turn (skip limit applies)
- **STOP!** — end turn early
- **SCORES** — open scoreboard modal
- Back — stop timer if running, pop navigation

Error state: **CHANGE!** (return to setup with settings) and **HOME!**

#### 7. Turn Summary Modal
Purpose: End-of-turn recap (both modes).

UI elements (shipped):
- **TURN OVER!** headline + team name
- **Classic:** “CORRECT GUESS!” or “NO POINTS THIS TURN”
- **Rolling:** “N MOVIES GUESSED” + scrollable title list
- Session points line (“Team X: N pts”)
- **NEXT TURN!** (green) — may trigger interstitial ad
- **SCORES!** (yellow)
- **FINISH!** (purple) — opens Game Over modal

#### 8. Scoreboard Modal
Purpose: Live session standings.

UI elements (shipped):
- Team rows with colour badge, name, score
- Active team highlighted between turns
- **CLOSE** button

#### 9. Game Over Modal
Purpose: Final session standings.

UI elements (shipped):
- **GAME OVER!** / **FINAL STANDINGS**
- Comic podium (2nd | 1st | 3rd) with team badges and scores; tie groups supported
- **CLOSE** → navigate Home

#### 10. Round Complete / Time Up (legacy)
**Removed as standalone screen.** Turn Summary modal handles end-of-turn for both modes.

### Empty States
- If no movies match the selected criteria, show a friendly message such as: “No movies found for this combination. Try changing the decade or language.”
- If a movie database category is not yet populated, show a clear message rather than crashing or showing a blank screen.

### Loading States
- Loading from bundled JSON should feel negligible; optionally show a subtle flash only if parsing is visibly slow on low-end devices.
- The movie title should appear synchronously once a row is selected (no waiting on network).

### Error States
- If movie generation fails, show a friendly error and allow the user to try again.
- If the timer encounters an issue, allow the user to restart the round or return home.
- If a movie row has no `cast_hints`, the Show Hint control follows existing “no hints available” behaviour.
- Avoid technical error messages for users.

---

## 14. Technical Considerations

### Recommended Tech Stack
The app is developed using **Flutter**.

**Shipped MVP stack:**
- Mobile framework: Flutter
- Language: Dart (SDK >=3.0)
- Target platforms: iOS and Android
- State management: **StatefulWidget** local state per screen (Riverpod listed as future refactor option)
- Routing/navigation: **go_router** ^14
- Local persistence: **shared_preferences**
- Typography: **google_fonts** (Bangers for comic headings)
- Audio: **audioplayers** (time-up SFX)
- Ads: **google_mobile_ads** ^6
- Native splash: **flutter_native_splash**

**Planned (not yet in pubspec):**
- firebase_analytics
- firebase_crashlytics
- Local data storage: bundled JSON for initial MVP catalogue
- Future remote backend, optional: Supabase or Firebase for catalogue distribution only (still no third-party movie API dependency unless explicitly added later)
- Analytics: Firebase Analytics
- Crash reporting: Firebase Crashlytics

### Flutter Architecture Approach
The app should follow a layered architecture rather than placing all logic directly inside UI widgets.

Recommended layers:

#### Presentation Layer
Responsible for:
- Screens
- Widgets
- UI state
- User interactions
- Navigation triggers

Examples:
- HomeScreen
- StartGameScreen
- MovieRevealScreen
- SettingsScreen

#### Application / State Layer
Responsible for:
- Managing selected game criteria
- Managing generated movie state
- Managing timer state
- Coordinating user actions
- Calling repositories/services

Examples:
- GameSetupController
- MovieGenerationController
- TimerController
- SettingsController

#### Domain Layer
Responsible for:
- Core business rules
- Movie generation rules
- Difficulty metadata (catalogue tagging and display; not user filtering)
- Timer rules
- Entity models

Examples:
- Movie entity
- GameCriteria entity
- GameMode enum (oneVsOne, rolling)
- TimerDuration entity
- generateRandomMovie use case
- filterMoviesByCriteria use case

#### Data Layer
Responsible for:
- Reading the curated movie catalogue from bundled assets
- Saving local settings
- Parsing JSON into app models

Examples:
- MovieRepository
- MovieLocalDataSource
- SettingsRepository

### Actual Folder Structure (shipped)

```text
lib/
  app/
    router.dart          # go_router routes
    theme.dart           # AppTheme, comic card styles
  core/
    constants/
      game_constants.dart
      ad_constants.dart
    widgets/             # AdScaffold, ComicButton, backgrounds, etc.
  models/
    game_mode.dart
    game_settings.dart
    movie.dart
  screens/
    home/
    howto/
    reveal/              # movie_reveal_screen, game_finish_modal
    setup/               # setup_wizard + lobby comic widgets
    settings_screen.dart
    splash_screen.dart
  services/
    ad_service.dart
    analytics_service.dart
    movie_service.dart
    settings_service.dart
    sfx_service.dart
    timer_controller.dart
  widgets/
    app_dialog.dart
  main.dart
assets/
  data/movies.json       # consolidated runtime catalogue
  images/                # backgrounds
  sounds/time_up.mp3
  enjoy_game_cover.jpg
```

A feature-folder refactor (see earlier PRD sketch) remains optional.

### Backend Requirements
For the MVP, movie data is **bundled** with the app; there is **no** movie metadata API at runtime.

MVP approach:
- Store the curated movie list inside the app as bundled JSON (or equivalent asset).
- Treat the bundled file as the single source of truth for generation, titles, and hint text.
- No network round-trips for gameplay movie content.
- Changing the catalogue ships with a new build (or a future remote-fetch feature if added later).

Future backend option ( catalogue delivery only):
- Store or host the curated movie list via Supabase or Firebase so content can update without a full app redeploy.
- On first launch or refresh, download JSON into local storage; **still** no mandate to call third-party movie APIs—only your own hosted bundle.
- Version the catalogue file and handle parse errors gracefully.

### Movie Catalogue Strategy
The curated movie catalogue is the **only** runtime source for playable movie data.

Each row should supply at minimum:
- Movie title (authoritative string shown in game)
- Language/category
- Release year
- Decade
- Difficulty
- Kids-friendly flag, where relevant
- Optional plain-text **cast hints** (authored in catalogue; no live fetch)

Poster URLs and external IDs are **not** required for MVP; omit them from the shipping schema unless retained for internal authoring notes.

### API keys and secrets (MVP movie data)
- The MVP does **not** require movie-database API keys in the client.
- If unrelated services (e.g. future analytics experiments) need keys, follow standard practice: environment-based config, never commit secrets, use a backend proxy when a key must stay private.

### Offline Support
Movie play is **offline-first** by design: catalogue is on device.

Offline behaviour:
- Movie generation and hints work without network as long as assets load.
- No dependency on online metadata for a correct title.

### Bundled data and performance
- Prefer a single parse of `movies.json` (or equivalent) at startup or first use, with in-memory indices for filters.
- Hint text is just strings—no async “metadata load” step for gameplay.

### State Management
**Shipped approach:** StatefulWidget with local state in `SetupWizardScreen` and `MovieRevealScreen`. Services are singletons (`MovieService`, `AdService`, `AnalyticsService`, `SettingsService`).

State managed in Movie Reveal:
- Active team index and session scores
- Timer countdown (`TimerController`)
- Movie reveal hidden/visible flag
- Rolling guessed titles and turn exclusion IDs
- Skip counter and skip pool
- Loading / error / swapping states

Riverpod remains a recommended future refactor if complexity grows.

### Third-Party Integrations (MVP runtime)
| Integration | Status |
|-------------|--------|
| Google AdMob (banner + interstitial) | **Shipped** — test IDs in debug |
| Firebase Analytics | **Planned** — event facade ready |
| Firebase Crashlytics | **Planned** — not in pubspec |
| TMDb / OMDb / IMDb | **Out of scope** |

### Error Handling
The app should handle errors gracefully.

Examples:
- If no movie exists for selected criteria, show a friendly no-results message.
- If local catalogue parsing or loading fails, show a clear error and retry option (e.g. reinstall or contact support).
- If a row has no cast data, the details card omits the CAST section (title and metadata chips still show).
- Avoid exposing low-level parse errors to users.

### Testing Requirements
Recommended test coverage:
- Unit tests for movie filtering and random generation logic
- Unit tests for language/category and decade filtering (all difficulties included)
- Unit tests for skip-pool movie selection
- Unit tests for timer countdown behaviour
- Repository tests for local movie data parsing
- Widget tests for key screens
- Integration tests for the core game flow

Core flow to test:
1. Open app
2. Navigate to Start Game
3. Select game mode, language/category, optional decade, timer, and skip limit
4. Generate movie
5. Skip movie (pre-timer) within limit; verify skip counter and pool behaviour
6. Start timer
7. **Classic:** GUESSED!, SKIP!, or STOP! during turn; verify Turn Summary and scoring
8. **Rolling:** GUESSED!, SKIP!, verify pool-only skips after limit, Turn Summary with title list
9. NEXT TURN!, SCORES!, FINISH! (Game Over podium), return home

### External movie APIs

Not used in MVP. Historical PRD references to TMDb are superseded by **Movie Data Strategy** and **No external movie API (MVP runtime)** in §8 Functional Requirements.

### Performance Requirements
- App should launch quickly.
- Movie generation should feel instant.
- Timer should run smoothly without lag.
- Game page must not depend on image loading; title renders from local catalogue immediately.
- The app should remain responsive on mid-range iOS and Android devices.

### Security and Privacy Requirements
- No account system is required for the MVP.
- Do not collect unnecessary personal data.
- Do not store sensitive user information.
- Use secure storage only if future features require sensitive local data.
- Ensure analytics events avoid personal identifiers.

### Build and Release Considerations
- Use Git and GitHub for version control.
- Maintain separate development and production configurations.
- Use Flutter build tools for iOS and Android releases.
- Add CI/CD later using GitHub Actions, Codemagic, or similar.
- Prepare app icons, splash assets, store screenshots, privacy policy, and app descriptions before launch.

---

## 15. Risks and Assumptions

### Key Assumptions
- Users will want a fast, low-friction way to generate movie titles for in-person charades.
- Users will prefer choosing criteria such as language/category, decade, and timer duration before playing.
- A **bundled** curated movie catalogue shipped with the app is sufficient for MVP quality without calling external movie APIs at runtime.
- **Cast hints**, when desired, come from catalogue-authoring workflows (manual or offline tooling)—not stitched from live metadata during play.
- The app does not need user accounts for the MVP.
- The app can deliver value even if some movies do not have cast hints.
- Difficulty can be reasonably assigned using popularity, recognisability, and actability.
- The primary usage pattern will be occasional group play rather than daily solo use.

### Product Risks

#### Risk: Movie suggestions may not feel good enough
If users repeatedly regenerate movies, it may indicate that the movie catalogue is too small, too niche, inaccurate, or poorly matched to their selected criteria.

Mitigation:
- Track movie_regenerated events by language/category and decade (include generated movie’s difficulty as a property).
- Add more movies to weak categories.
- Review movies with high regeneration rates.
- Improve difficulty ratings based on beta feedback.

#### Risk: Difficulty ratings may feel subjective
Users may disagree with whether a movie is Easy, Medium, or Hard.

Mitigation:
- Define difficulty using popularity, recognisability, and actability.
- Assign difficulty manually during catalogue creation.
- Collect beta feedback on whether movies felt too easy or too hard.
- Adjust difficulty ratings after real gameplay testing.

#### Risk: Some filter combinations may have too few movies
Certain combinations, such as a specific language and older decade, may produce limited results.

Mitigation:
- Track no_movie_found events.
- Set minimum content targets before launch.
- Prioritise the most popular combinations first.
- Since decade is optional, users can broaden results by leaving the decade filter empty.
- Including all difficulty levels by default maximises the available pool for each language/decade combination.

#### Risk: Disney/Kids content may include unsuitable movies
The Disney/Kids category needs to be appropriate for children and family play.

Mitigation:
- Manually review all Disney/Kids movies.
- Add an is_kids_friendly flag to the movie catalogue.
- Avoid movies with mature themes, intense violence, or unsuitable content.
- Beta test this category with families where possible.

### Technical Risks

#### Risk: Catalogue quality gaps (regional or niche titles)
Thin coverage per filter, questionable release years, misspellings, or weak/over-revealing hint copy may frustrate players.

Mitigation:
- Minimum movie counts per language/category before launch (see Launch Plan).
- Editorial review—especially Malayalam/Tamil/Telugu/Hindi spellings—and spot-check hints.
- Track `movie_regenerated` and `no_movie_found` analytics.
- Allow rows without hints; omit bad hints rather than auto-fetch.

#### Risk: Stale catalogue without remote updates
All content rides in the app bundle until a new release or a future remote-catalogue feature lands.

Mitigation:
- Lightweight content-update releases between major launches.
- Version the bundled JSON (`catalogue_version` field) early if remote fetch is added later.

#### Risk: Oversized bundled catalogue impacts startup memory
If the catalogue grows very large (post-MVP), parse time or memory footprint may increase.

Mitigation:
- Smoke-test startup on mid-range hardware as the list grows.
- Consider lazy-loading or binary encoding only if benchmarks show a problem.

#### Risk: Timer accuracy and app lifecycle issues
The timer may behave incorrectly if the app is backgrounded, paused, or interrupted.

Mitigation:
- Test timer behaviour when the app is backgrounded and resumed.
- Use reliable timer logic based on timestamps rather than only relying on tick counts.
- Add tests for timer countdown and no-time-limit mode.

### Business and Launch Risks

#### Risk: App may feel too simple compared with existing charades apps
Users may expect persistent match scoring, saved teams, or party-game features beyond the two MVP modes.

Mitigation:
- Keep MVP focused but polished.
- Ship **1 vs 1** and **Rolling** with clear How to Play copy.
- Prioritise speed, movie quality, readable titles, and hints.
- Add session leaderboards, saved team names, and themed packs after validating the core flow.

#### Risk: Store approval or policy issues
App store requirements around privacy, data usage, age rating, and third-party content need to be handled correctly.

Mitigation:
- Prepare a privacy policy before launch.
- Ensure analytics disclosures are accurate.
- Clearly document that Firebase (Analytics/Crashlytics) receives usage/crash telemetry; movie content is bundled—no runtime movie-database API calls.
- Complete app age rating carefully.

#### Risk: Copyright / originality of hint copy
Hints are authored as short factual descriptions; sloppy copy could echo proprietary plot summaries elsewhere on the web.

Mitigation:
- Write original, minimal cast-focused hints internally.
- Keep hints short for gameplay, not synopsis-length.

### Risk Priority Summary

High-priority risks:
- Movie catalogue quality (coverage, spelling, correctness)
- Regional-language title and hint editorial accuracy
- Filter combinations with too few movies

Medium-priority risks:
- Difficulty subjectivity
- Timer lifecycle behaviour
- Disney/Kids curation
- Catalogue freshness between app releases

Lower-priority risks for MVP:
- Lack of user accounts
- Lack of persistent leaderboards
- Lack of online multiplayer
- Lack of monetisation

---

## 16. Launch Plan

### MVP Launch Criteria
The MVP should be considered ready for launch when the app is stable, easy to use, and has enough quality movie content to support real group gameplay.

#### Product Readiness
- Users can launch the app and reach the Home Screen successfully. ✅
- Users can access Start Game, How to Play, and Settings from the Home Screen. ✅
- Users can complete the 6-step Setup Wizard. ✅
- Users can select game mode, language/category, decade, timer, and skip limit. ✅
- Users receive a random movie on Movie Reveal load. ✅
- **Classic:** GUESSED! scores 1 point; SKIP! during turn; Turn Summary after each turn. ✅
- **Rolling:** GUESSED! / SKIP! during timer; Turn Summary with guessed list. ✅
- Session scoreboard and Game Over podium. ✅
- Movie hidden until START!; title prominent during turn; no poster. ✅
- Cast shown in details card on reveal. ✅
- Sound and vibration settings. ✅
- AdMob banner + interstitial ads. ✅
- Firebase Analytics / Crashlytics SDK wiring. ⏳ Pending

#### Movie Catalogue Readiness
Shipped catalogue: **`movies.json`** with approximately **1,850** movies.

#### Movie Catalogue Readiness
Before public MVP launch, the curated movie catalogue should contain enough movies to avoid repetitive gameplay.

Suggested minimum content target:
- At least 30 movies per major language/category for the first beta.
- Ideally 50 to 100 movies per major language/category for public MVP launch.
- Each supported language/category should include movies across multiple decades where possible.
- Each movie should have a manually assigned difficulty level.
- Each movie should have release year and decade data.
- Each movie should be checked for title accuracy.
- Disney/Kids content should be checked for child-friendly suitability.

Supported MVP categories:
- English
- Hindi
- Tamil
- Telugu
- Malayalam
- Disney/Kids

#### Metadata Readiness
- Cast hints are **optional catalogue fields** authored and reviewed before ship.
- Rows without hints should still ship; Show Hint remains hidden or shows “no hints” per existing rules.
- Catalogue file is valid JSON (schema check in CI if available); no runtime dependency on external movie services.

#### Core Gameplay Quality
- Movie generation should feel instant or near-instant.
- The same movie should not appear twice in a row where possible.
- Timer countdown should be accurate and reliable.
- No Time Limit mode should work correctly.
- Stop button should end the round and reset the timer.
- Time Up, Generate New Movie, Change Criteria, and Home actions should work correctly.
- Sound and vibration settings should work if included in the MVP.

#### UX/UI Readiness
- The app should look polished and consistent across screens.
- The design should follow the cinema/comic-book/party-game visual direction.
- Buttons and text should be large enough for casual group use.
- The timer and movie title should be easy to read at a glance.
- Error messages should be friendly and non-technical.
- Empty states should clearly explain what the user can do next.
- The How to Play screen should explain the game clearly in under one minute.
- The app should feel fun, modern, and family-friendly.

#### Technical Readiness
- App builds successfully for both iOS and Android. ✅
- Analytics event facade implemented. ✅
- AdMob integrated (test IDs in debug). ✅
- Firebase Analytics / Crashlytics SDK integration. ⏳ Pending
- Unit tests for movie generation and timer. ⏳ Minimal / pending

#### Performance Readiness
- App launch time should feel quick.
- Movie generation should not noticeably lag.
- The app should remain responsive during the timer countdown.
- Title rendering and layout should be tested on mid-range devices with long movie names.

#### Privacy and Compliance Readiness
- Privacy disclosures must cover **Google AdMob** (shipped) and planned **Firebase** telemetry.
- Update store privacy labels to reflect bundled content, ads, and analytics.

#### App Store Readiness
- App name finalised.
- App icon created.
- Splash/logo assets created.
- App screenshots prepared for iOS and Android.
- App description written.
- Short promotional description written.
- Keywords or store listing metadata prepared.
- Privacy policy prepared and hosted.
- Support/contact email prepared.
- App age rating completed appropriately.
- TestFlight build prepared for iOS beta testing.
- Google Play internal testing build prepared for Android beta testing.

### Beta Testing Plan
Before public launch, run a small beta with real users playing in group settings.

Recommended beta group:
- 5 to 10 groups of friends or families
- Include users familiar with different movie languages/categories
- Include at least one group that tests Disney/Kids content

Beta testing goals:
- Confirm users understand how to start a game.
- Confirm movie suggestions feel relevant.
- Identify categories with too few or poor-quality movies.
- Check whether difficulty levels feel fair.
- Confirm the title is easy to read at a glance and cast hints help when used.
- Confirm the timer is easy to use during real gameplay.
- Identify confusing screens, unclear copy, or bugs.

Beta feedback questions:
- Was it easy to start playing?
- Were the movie suggestions good?
- Did you regenerate often? If yes, why?
- Did the difficulty levels feel accurate?
- Was the movie title easy to read on the game screen?
- Were cast hints useful or too revealing?
- Was the timer duration flexible enough?
- What language/category should have more movies?
- Would you use this again at another gathering?

### Public Launch Criteria
The app can move from beta to public launch when:
- Core game flow is stable.
- No critical bugs are found in beta testing.
- Users can complete rounds without guidance.
- Each MVP category has enough quality movies.
- Invalid or missing catalogue JSON does not silently break the app (clear error + fallback path where possible).
- Store assets and privacy requirements are complete.
- At least basic analytics and crash reporting are active.

### Post-Launch Improvements
Potential improvements after MVP launch:
- Add more movies to underused or underpopulated categories.
- Improve difficulty ratings based on user behaviour and feedback.
- Add persistent session leaderboards and saved team names.
- Add more language categories.
- Add themed movie packs.
- Add premium/ad-free option.
- Add custom movie lists.
- Optional movie poster on game page, if desired later.
- Add remote catalogue updates through a backend.

---

## 17. Remaining Open Questions

### Resolved by implementation
1. **Classic mode teams:** **1–5 teams** rotate turns; not limited to two teams.
2. **Classic scoring:** App tracks session points; **GUESSED!** = +1 point; scoreboard and Game Over podium shipped.
3. **Rolling — wrong guess:** **GUESSED!** is honour-system only; no undo.
4. **Setup ownership:** One setup session applies to the whole match; criteria retained until user navigates back to change them.
5. **Turn Summary timing:** Modal dialog overlay (both modes).
6. **Button labels:** **START!**, **GUESSED!**, **SKIP!**, **STOP!**, **NEXT TURN!**, **SCORES!**, **FINISH!**, **GOT IT!**
7. **Mode naming:** UI = **Classic** / **Rolling**; analytics = `1_vs_1` / `rolling`.
8. **Rolling in-turn skip:** Shipped — **SKIP!** during active turn without scoring.
9. **Skip limit:** Slider at setup; unlimited default; pool-only after limit.

### Remaining launch items
1. Wire **Firebase Analytics** and **Crashlytics** SDKs (event facade exists).
2. Replace AdMob placeholder production IDs in `AdConstants`.
3. Decide: wire in-app SplashScreen as default route or remove unused widget.
4. Decide: add **Show Hint** toggle vs keep auto-visible cast after reveal.
5. Decide: enable pre-timer **SKIP!** before first **START!** (UI scaffold exists).
6. Final app icon and store listing assets.
7. Final monkey logo integration (enjoy games branding).
8. Editorial review of all cast hints in launch catalogue.
9. Privacy policy covering AdMob + planned Firebase telemetry.
10. Unit/widget tests for core flows (minimal coverage today).

---

## 18. Summary of Key MVP Decisions

- Product name: Dumb Charades
- Company name: enjoy games
- Framework: Flutter (Dart >=3.0)
- Platforms: iOS and Android
- App version: 1.0.0+1
- User accounts: not required
- Game modes: **Classic** (UI) / `oneVsOne` (code) — one movie per turn, 1 point per guess; **Rolling** — many movies per turn with guessed list
- Mode analytics values: `1_vs_1` | `rolling`
- Teams: **1–5** with colour-coded names
- In-session scoreboard + Game Over podium: **shipped**
- Persistent leaderboards / match history: future feature
- Timer: **START!** reveals movie and begins timer; **STOP!** ends turn; no pause/resume
- Setup timer UI: slider 0–10 minutes; Settings retains full preset dropdown for default
- Movie title: hidden until **START!**; hero element during turn; no poster
- Cast hints: shown in details card on reveal (no Show Hint toggle yet)
- Movie catalogue: bundled `movies.json` (~1,850 titles); session guessed-movie exclusion
- No TMDb / OMDb / IMDb at runtime
- Ads: Google AdMob banner + interstitial (frequency-capped)
- Analytics: event facade shipped; Firebase SDK pending
- Crash reporting: Firebase Crashlytics planned
- Design: comic-book / cinema party-game style; Bangers font; purple-pink-orange gradients
- Navigation: go_router (`/home`, `/setup`, `/movie-reveal`, `/howto`, `/settings`)
- Native splash: flutter_native_splash (yellow + cover art)
- MVP categories: English, Hindi, Tamil, Telugu, Malayalam, Disney/Kids
- Language filter: required, multi-select
- Decade filter: optional, multi-select, strict when selected
- Difficulty filter: not in setup; all levels included; label shown on game screen
- Skip limit: slider at setup — unlimited (default) or 0–10; in-turn **SKIP!** in both modes
- Turn Summary: modal after every team turn (both modes)
- Sound: time-up MP3 + Settings toggle
- Vibration: haptic on stop/time-up + Settings toggle
