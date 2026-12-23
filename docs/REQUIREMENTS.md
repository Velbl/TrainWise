# TrainWise: initial requirements

Status: agreed on 19 December 2026. Items marked **[decided]** were chosen by the owner; **[proposed]** ones were defaults, all accepted that day.

## 1. Product

A mobile-first app for tracking gym training, body measurements and protein/calories, with goals and clear charts. First user: the owner; later maybe others. Published as a web app on GitHub Pages, installable to the home screen.

It must look like FinWise's sibling: same publisher, same design language, same working rules.

**Main promise:** logging a set takes about two seconds, with one hand, without signal.

### Measurable targets [proposed]

| Target | Value |
|---|---|
| Log a set identical to the pre-filled one | 1 tap |
| Log a set with changed kg or reps | at most 4 taps for a +/- step or two typed digits, no system keyboard |
| A saved set is visible and stored locally | under 100 ms, with or without network |
| Add a saved food | at most 2 taps from the Food tab |
| Log body weight | at most 3 taps from Home, plus the digits |
| Reopening the app mid-workout | returns to the active workout with nothing lost |

## 2. Decisions

1. **Storage [decided]:** local first, synced in the background to a Google Sheet in the user's Drive. On first sign-in the app creates a `TrainWise` folder with a `TrainWise` sheet from its own template, exactly as FinWise does. No `.xlsx` is in the repository.
2. **Workout flow [decided]:** routines that can be edited live. Starting one pre-fills exercises with last time's sets and kg.
3. **Food [decided]:** "My foods", one tap. Protein and kcal only at first. A built-in table of plain foods (`assets/foods.csv`) comes with the app.
4. **Goals [decided]:** strength per exercise, body weight, training consistency, daily protein/kcal.
5. **Languages [decided]:** English and Serbian (Latin), as in FinWise. Switching the language also switches the names of exercises and foods (Dips / Propadanja).
6. **Units [decided]:** metric only (kg, cm). Store kg with two decimals.
7. **History [decided]:** start fresh; the old workbook is not imported.
8. **Platforms [decided]:** an Android app (APK) for the owner's phone, installed over Wi-Fi as in FinWise, and the web app on GitHub Pages, from the same code. One active device in v1. The APK and the web app on one phone store data separately, so they count as two devices.
9. **Rest timer [decided]:** not wanted.
10. **Running and distance [decided]:** not wanted.
11. **Training types [decided]:** Strength, Hypertrophy and Endurance, chosen by the user for each exercise.
12. **Calorie goal [decided]:** a number to land near, not a maximum or minimum.

## 3. Features

### 3.1 Training (MVP)

- **Exercises:** the user adds their own: name, muscle group, type (weight x reps, bodyweight with optional added kg x reps, time), default training type, optional note, weight step (default 2.5 kg). Archive instead of delete, so history stays intact. Offer a small optional starter list.
- **Exercise names in two languages:** a built-in list holds common exercises in English and Serbian, and search matches both. An exercise picked from it, or typed with a name on it, shows in the app's language. For any other exercise the user can add the second name; until then the typed name shows in both languages.
- **Routines:** name and an ordered list of exercises with a target number of sets and an optional rep range.
- **Active workout:**
  - Start from a routine, from a past workout, or empty.
  - Each exercise shows last time's sets beside today's.
  - **Training type label:** Strength, Hypertrophy or Endurance for each exercise, pre-filled from the routine or the exercise and changeable with one tap. The user chooses it; the app never guesses it from the reps. The same exercise can have different types on different days, so "last time" means the last time with the same type; without one, the latest of any type is shown and labeled as such. The label is shown in the workout, in history and on charts.
  - Suggested reps, editable in settings: Strength 3-6, Hypertrophy 8-12, Endurance 12+ with light weight.
  - A set has kg, reps, a done tick and a warm-up flag. Plus/minus buttons use the exercise's weight step; tapping the number opens the in-app numpad.
  - Add, skip, swap and reorder exercises without changing the saved routine. On finish, offer to save the changes to the routine.
  - "How it felt": one tap on a 1-5 scale, per workout and optionally per exercise. On finish, an optional free-text description sits below the scale. Never required.
- **Finish:** duration, volume, new personal records.
- **History:** calendar and list; past workouts can be edited, and deleted with undo.

### 3.2 Food (MVP)

- **Built-in plain foods:** `assets/foods.csv` ships with the app and works offline: generic foods only (chicken breast, wings, eggs, rice), no brands. Search covers both languages. Using one adds it to "My foods", where its values can be edited.
- **Categories in the lists:** "Add exercise" and "Add food" have a row of chips under the search field (exercises: the 12 muscle groups; foods: my meals, meat, fish, eggs and dairy, grains, vegetables, fruit, legumes and nuts, other). One at a time, search works within it, "Search in all" shows when only other categories match. Nothing is stored: foods take the category from `foods.csv` (own foods from the built-in food they came from, otherwise "Other"). A stored category for own foods (new column, sheet upgrade) is not built yet.
- **Raw or cooked:** always shown next to the name, because the same food differs a lot (100 g of raw rice has almost three times the kcal of cooked).
- **My foods:** name, base amount and unit (100 g, 100 ml or 1 piece), protein and kcal per base amount, and a usual portion (e.g. 150 g). Carbs and fat exist in the data model but stay hidden until enabled in settings.
- **Logging:** tap a food = its usual portion today; long press = type another amount in g, ml or pieces. Foods are sorted by recent and frequent use.
- **Quick add:** protein and/or kcal without creating a food.
- **Meals:** save several foods with their amounts as one entry, e.g. oats 50 g + casein 33 g + hazelnuts 20 g. Copy a previous day.
- **Snapshot rule:** a log entry stores its own protein and kcal, so editing a food never changes past days.
- **Sanity check:** warn, without blocking, when a value is implausible, e.g. protein x 4 is clearly more than the kcal, or a day has over 500 g protein.
- **Missing days:** averages count only logged days and say how many there were.

### 3.3 Body (MVP: weight)

- Weight with a date, and a 7-day average line drawn over the raw points.
- Optional, off by default: smart-scale values (body fat %, fat mass, skeletal muscle, body water, basal metabolic rate) entered on one form, and waist, chest, arm, thigh. BMI is calculated from height, never typed.

### 3.4 Goals and progress (MVP)

| Goal | Input | Progress |
|---|---|---|
| Strength | exercise, kg x reps, optional training type and date; several per exercise | Strength type: best estimated 1RM against the target's. Other types: best reps at the target kg or more |
| Bodyweight exercise | added kg (may be 0) x reps | best reps at that added kg or more |
| Body weight | target, optional date | 7-day average against start and target |
| Consistency | workouts per week | this week's count, streak in weeks |
| Protein | daily target | ring for today, average over logged days |
| Kcal | daily target to land near | on target within 10%; under or over is shown neutrally, not as an error |

- **Estimated 1RM:** Epley, `kg x (1 + reps / 30)`; for 1 rep, the lifted kg. Use only working sets of 1-12 reps and label the result as an estimate. For bodyweight exercises use body weight + added kg, with the body weight nearest to that day; without one, show reps and added kg only.
- **Overall strength trend [decided], the main chart:** one line showing whether the user is getting stronger across all exercises. Proposed calculation:
  - For each exercise and week, take the best estimated 1RM from Strength and Hypertrophy sets. If an exercise was skipped, carry its value forward for up to 4 weeks.
  - The line starts at 100. Each week it moves by the geometric mean of the changes (the average of the log ratios) of the exercises that have a value in both weeks, so lifts that go up and back down leave no false gain, adding or dropping an exercise causes no jump and heavy lifts don't dominate.
  - Show "+8% since March" rather than a bare index number, and let the user tap through to the exercises behind it.
- **Other trends:** average kg, total reps, sets and volume (kg x reps) per week, overall and per exercise, each with a trend line. Filter by training type and by 1, 3, 6, 12 months or all.
- **Training type charts:** a donut with the share of working sets per type, and points in exercise charts marked by type. Use three shades of purple, always with a text label.
- **Also:** workouts per week, sets per muscle group per week, body weight, protein and kcal.
- Endurance sets count in reps, sets and volume but not in estimated strength, where light sets with many reps would mislead.
- Show a forecast date only with enough data, and label it as a projection.

### 3.4a Exercise pictures (issue #7, step 1)

31 built-in exercises show a picture from wger (CC BY-SA, one style of line drawing, about 330 KB in total). It is small in the list and larger on the exercise, with author and license. Exercises without a picture show a plain icon. Pictures are bundled, so they work offline. Decided: one picture per exercise, and no mixing of styles: exercises without a matching drawing stay without a picture. Not done yet: own photos (stored on the device, not in the backup) and backing them up to Drive.

### 3.5 Later, not in the MVP

Open Food Facts search and barcode, supersets, progression suggestions, programs over several weeks, plate calculator, calories burned and daily surplus/deficit, progress photos (on the device only, never in the sheet), CSV export, Health Connect / Apple Health, sharing routines.

### 3.6 Intro tour

Five swipeable pages (train, exercises, food, body and goals, progress and backup) open once on the first start of Home after sign-in, and again from Settings, "Show intro". No data, no network. Whether it was seen is stored locally (`intro.tour`) and reset on sign-out. It is separate from the first-steps card.

## 4. Screens [decided]

Five tabs with Home in the middle, as in FinWise:

| Tab | Content |
|---|---|
| Train | Start / resume workout, routines; segment: History |
| Food | Today's totals, my foods, quick add |
| **Home** | Today: next routine, protein and kcal rings, weight trend, week's workouts, goals |
| Body | Weight and optional measurements |
| Progress | Goals; segment: Charts |

During a workout, every tab shows a slim "resume workout" bar. Home tiles switch tabs; they don't push second copies of a page.

## 5. Publisher identity (shared with FinWise)

- **Copy the theme** from FinWise `lib/theme/fw_theme.dart` and keep the values:

| Token | Hex | Meaning in TrainWise |
|---|---|---|
| bg / surface / surfaceHigh / outline | `#14161F` / `#1E2432` / `#2A3142` / `#3A3F50` | surfaces |
| accent (mint) | `#4ECDC4` | actions, selected, done |
| positive | `#2ECC71` | personal record, goal reached |
| negative | `#FF6B6B` | errors, delete |
| warning | `#FFB84D` | warning, sync pending too long |
| blue | `#4A9FFF` | body |
| purple | `#B084CC` | strength |
| orange | `#FF8C42` | food |
| textMuted / textDisabled | `#9CA3AF` / `#6B7280` | secondary text |

- Radii 8 / 12 / 20. Spacing 4 / 8 / 16 / 24 / 32. Filled mint primary button, 48 px high, radius 12.
- Same bottom navigation, segmented tabs, in-app numpad, cards, settings button position and chart style.
- **Logo:** same rounded-square teal gradient with a white rounded "T" in place of the "F"; wordmark "TrainWise"; tagline in the same pattern, e.g. "Track Training. Wisely."
- One meaning per color. SnackBars only for errors and undo; success is shown in place.
- FinWise's December 2026 UX review found scattered colors, radii, font sizes and about 208 SnackBars. Start with tokens for all of them and no hardcoded values in pages.

## 6. Architecture

```
pages / widgets -> providers -> TrainRepository -> local database (source for the UI)
                                                      |
                                                 outbox of changes
                                                      |
                                                 SyncService -> SheetsClient -> Google Sheets / Drive
```

- Flutter, pinned to the same version as FinWise (3.47.1 in its CI), `provider`, `fl_chart`, `intl`, `googleapis`, `google_sign_in`.
- **UI rule:** pages talk only to `TrainRepository`. It writes locally and returns; nothing in the UI waits for the network.
- **Local database:** must work in mobile browsers (IndexedDB) and on Android. Compare `drift` and `sembast` in a short spike, including on GitHub Pages, which can't set custom response headers.
- **Sync:** each record has a UUID, `updatedAt` and `deletedAt`. Changes wait in the outbox and go out in batches; retries must not create duplicates. Between devices the latest `updatedAt` wins per record.
- **Sheet:** readable by a person, one table per sheet, accessed through named ranges, with a schema version. In v1 the app is the only writer: the sheet serves as backup, restore on a new device, and analysis. Manual edits are not imported.
- **Sign-in, as in FinWise:** the first start needs Google sign-in and a connection. The app looks for an existing `TrainWise` sheet it created; only if there is none does it create the folder and the sheet. A failed search must never be treated as "no sheet", or the user gets duplicates.
- **After that, offline:** later starts open straight to the local data, even when the Google session has expired. Show sync state discreetly ("synced", "3 waiting", "tap to reconnect").
- **Template:** generated by code from one schema file, like FinWise's `TemplateService` and `SheetSchema`, with a template version for later upgrades.
- **Sign-out:** warn if changes are still waiting, then clear that account's local data.

### Data model

| Table | Fields besides id, updatedAt, deletedAt |
|---|---|
| Exercises | catalogId?, nameEn?, nameSr?, muscleGroup, type, defaultTrainingType, weightStep, note, archived |
| Routines | name, order, archived |
| RoutineExercises | routineId, exerciseId, order, trainingType, targetSets, repsMin, repsMax |
| Workouts | routineId?, startedAt, finishedAt?, feeling?, note |
| WorkoutExercises | workoutId, exerciseId, order, trainingType, feeling?, note |
| Sets | workoutExerciseId, order, kg? (added kg for bodyweight), reps?, seconds?, warmup, done |
| Foods | name, fdcId?, state?, pieceGrams?, baseAmount, unit, usualAmount, protein, kcal, carbs?, fat?, archived |
| Meals / MealItems | name / mealId, foodId, amount |
| FoodLog | date, foodId?, name, amount?, unit?, protein, kcal, carbs?, fat? |
| BodyLog | date, metric, value |
| Goals | type, exerciseId?, trainingType?, target, targetReps?, direction, startValue, startDate, targetDate?, status |

Days are local calendar dates, not UTC timestamps.

### Known traps

- **Shared origin:** FinWise and TrainWise both live on `velbl.github.io`, so they share browser storage. Prefix every `shared_preferences` key and database name with `trainwise`, and never clear all storage.
- **Offline start on the web:** data stored offline is useless if the page can't load. The service worker that Flutter 3.47.1 generates only unregisters itself, so the app needs its own. Test in airplane mode on a real phone.
- **Browser storage can be evicted** when the phone runs low on space, and is lost if the user clears site data. Request persistent storage, encourage installing, and show a reminder when there is unsynced data.
- **Web sign-in expires** and may need a user tap. Failed sync must never block or lose a log.
- **OAuth:** use a separate Google Cloud project, so the consent screen says TrainWise. Request only `email` and `drive.file`: broader Drive or Sheets scopes require Google verification.
- **Public repo:** free GitHub Pages needs one. Never commit `TrainWise.xlsx`, real training or body data, or keys. Tests use invented data.

## 7. Working rules (from FinWise)

- `CLAUDE.md`, schema doc, changelog and design system kept up to date in the same commit as the change.
- Feature branches and pull requests; master deploys to Pages.
- CI on every PR: generated l10n committed, formatting, analyzer (start at zero issues), tests, web build, secret scan.
- All UI text in both `.arb` files. `debugPrint`, never `print`. Accept comma and dot in numbers.
- Quarterly releases tagged `vYYYY.Q`.
- A privacy page at `web/privacy.html`. Give the manifest, page title and icons real names and colors; FinWise still has Flutter defaults in some of these.

## 8. Phases

1. **Foundation:** repo, theme, navigation, l10n, CI, Pages deploy, local database, offline start proven on a phone, Google sign-in, and creating the folder and sheet from the template.
2. **Training and sync:** exercises, routines, active workout, training types, history, background sync of these to the sheet, and restore from the sheet on a new device. Usable in the gym from here.
3. **Progress and body:** weight, overall strength and other trends, goals, Home.
4. **Food:** built-in foods, my foods, quick add, meals, targets.
5. **Polish:** onboarding, accessibility.

## 9. Open questions

None. The first ones were answered on 19 December 2026: the third training type is Endurance, and the [proposed] items are accepted.

## 10. Food data

`assets/foods.csv` was built from USDA FoodData Central, SR Legacy (October 2021 release), which is public domain. Credit it in the app as "U.S. Department of Agriculture, Agricultural Research Service, FoodData Central".

- Values are per 100 g of the edible part, without bone. `fdc_id` and `usda_description` identify the source record.
- `usual_g` is a suggested portion chosen for this project, not USDA data. `piece_g` is USDA's weight of one piece.
- `name_sr` is a translation; have a native speaker read it once.
- A built-in table is preferred over live lookups: plain foods hardly change, it works offline, and a public web app can't hide an API key.
- Local foods that USDA lacks (kajmak, ajvar, skyr, burek) are added by the user.

## 11. Lessons from the old workbook

The workbook had sheets for goals, weekly trainings, nutrition, nutritional values and meals. It is an idea source only.

| In the workbook | In TrainWise |
|---|---|
| A goal per exercise for each training type | several strength goals per exercise |
| One cell per exercise and week with average reps and average kg, worked out by hand | every set stored on its own; averages are calculated |
| Reps and kg sometimes typed into each other's columns | fixed, labeled kg and reps fields, pre-filled from last time |
| Pull-ups and dips as "BW" or as added kg | bodyweight type with optional added kg |
| Each week adds five more columns | dated records, with history and charts |
| Foods per 100 g, and meals built by formulas with multipliers | amounts typed directly in g, ml or pieces |
| Empty nutrition days counted as 0, which distorts weekly averages | only logged days count |
| Some impossible daily macro totals | sanity check on entry |
| Training and food logs stop after a few weeks | entry speed comes before features |
