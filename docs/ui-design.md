# UI design

The Flutter app uses an original dark design system built on a deep blue-charcoal
base with one warm amber accent, restrained data hues (coral for workout minutes,
periwinkle for workout count, mint for positive status) and heavy Inter display
type. The layout language follows reference-inspired principles: single focus per
surface, hero metrics, tonal surfaces over borders, generous rounding, a floating
glass pill navigation and honest empty states. It intentionally does not use the
legacy light lime/sage palette or the reference product's pink/lime signature.

Nothing in this redesign changes app behaviour: routes, controllers, drift schema,
platform bridges, strings (`lib/core/strings.dart`), widget keys, semantics labels
and callbacks are unchanged.

## Flutter implementation (current)

The Flutter app (`flutter/lib/`) exposes tokens as static constants plus
`ThemeExtension`s and composes screens from reusable widgets:

* Tokens: `flutter/lib/core/theme/wise_colors.dart`,
  `wise_dimens.dart`, `wise_typography.dart`, `wise_tokens.dart`,
  `wise_glass_tokens.dart`, `wise_theme.dart` (`motionfitTheme()` returns a dark
  Material 3 theme with `WiseTokens.dark` and `WiseGlassTokens.dark` extensions).
* Widgets: `flutter/lib/shared/widgets/` — `WiseCard`/`StatCard`,
  `WiseButton` (+ primary/secondary/tertiary/destructive), `WiseIconButton`
  (tonal/accent/ghost, 48dp, required semantic label), `StatusPill`,
  `WiseTextField`, `WiseDropdownField`, `WiseSwitchRow`, `SectionHeader`,
  `EmptyState`, `GoalProgressBar`, `StepRing`, `WiseBarChart`/`WiseLineChart`,
  `StepHistoryRow`, `WorkoutRow`, `FloatingNavBar`, plus motion helpers honoring
  `MediaQuery.disableAnimations` and reduced-motion system scale.
* Components keep the native contracts (48dp targets, semantic labels, animated
  progress/ring/nav). Icons use Material glyphs from `material_ui`.
* Glass treatment: `WiseGlassTokens` supplies three dark presets
  (`GlassTone.surface`, `.hero`, `.nav`) with translucent gradient fills, hairline
  borders/highlights, a soft ambient shadow and blur radii (20 / 20 / 30).
  `WiseGlassBackdrop` paints the static dark base with faint indigo/amber/teal
  blooms; `GlassSurface` / `GlassCard` provide the clipped `BackdropFilter`
  panels. Today, Run, Settings, Onboarding and the gallery sit on the backdrop;
  the floating navigation is a frosted pill on every tab.
* Strings are centralised in `flutter/lib/core/strings.dart` (English-only, same
  copy as native `strings.xml`; `intl` with `Locale.US` formatting). The
  redesign added no strings and no dependencies; fonts stay bundled.
* Gallery/widgetbook: `flutter/lib/shared/gallery/design_system_gallery.dart`.
  Behaviour tests: `flutter/test/shared/design_system_test.dart` and
  `glass_surface_test.dart`; golden tests tagged `golden` under
  `flutter/test/shared/design_system_golden_test.dart`.

## Palette (Flutter dark system)

Defined in `flutter/lib/core/theme/wise_colors.dart`.

| Token | Value | Used for |
|---|---|---|
| `bg` | `#0A0E13` | screen background |
| `surface` | `#131A22` | standard cards, hero chart cards |
| `surfaceRaised` | `#1A232E` | inputs, rows, selected tiles, tonal icon buttons |
| `surfaceTop` | `#232F3D` | secondary buttons, toasts, switch track |
| `heroSurface` | `#182230` | focal metric cards (Today steps, Steps hero, timer, charts) |
| `hairline` | `#2A3644` | subtle borders/dividers |
| `textPrimary` | `#F3F6FA` | headings and values |
| `textSecondary` | `#A9B4C4` | body copy, labels |
| `textMuted` | `#8795A8` | captions, chart axes |
| `accent` | `#FFB454` | primary actions, steps progress, selected nav pill, links |
| `onAccent` | `#1A1206` | content on amber |
| `accentStrong` | `#FFD08A` | pressed/emphasis on amber |
| `accentSoft` | `#3B2B15` | accent icon circles |
| `accentTrack` | `#4E3D24` | unfilled steps ring track |
| `accentMuted` | `#80FFB454` | chart goal lines |
| `minutes` | `#FF7F6E` | workout-minutes data and icon |
| `count` | `#93A9FF` | workout-count data and cadence |
| `positive` | `#3ED8B5` | success, active tracking, saved summary |
| `positiveSoft` | `#12332E` | positive containers |
| `warning` | `#FFD166` | paused/interrupted/app-open-only status |
| `negative` | `#FF6B81` | destructive actions, errors |
| `negativeSoft` | `#3A1A22` | destructive buttons and error containers |

Amber is reserved for primary actions and the key progress figure. Coral,
periwinkle and mint appear only on the metrics or status they describe. All text
tiers clear WCAG AA on their surfaces (measured: primary 16.2:1, secondary 8.35:1,
muted 5.2–5.75:1, accent-on-surface 9.94:1, onAccent-on-accent 10.5:1, minutes
7.1:1, count 7.8:1, positive 9.8:1, negative-on-raised 5.8:1).

**Elevation is surface contrast** for flat `WiseCard`s. Glass surfaces add a wide,
low-alpha ambient shadow (`0x4D000000`) plus a static gradient fill and hairline
highlight so frosted panels read as glass over the backdrop.

## Typography

Inter is bundled (`inter_regular` 400, `inter_semibold` 600, `inter_black` 900)
so the app stays fully offline.

| Role | Style | Size / weight |
|---|---|---|
| Hero number | `WiseType.hero` | 68sp, Inter 900, tabular, 1.0 line height |
| Screen title | `WiseType.screenTitle` | 34sp, Inter 900 |
| Section title | `WiseType.sectionTitle` | 20sp, Inter 600 |
| Card title | `WiseType.cardTitle` | 16sp, Inter 600 |
| Overline / label | `WiseType.overline` / `label` | 12sp / 14sp, Inter 600 |
| Body | `WiseType.body` / `bodyStrong` | 16sp, Inter 400 / 600 |
| Secondary | `WiseType.secondary` | 14sp, Inter 400 |
| Caption | `WiseType.caption` | 12sp, Inter 500 |
| Metric | `WiseType.metric` / `metricLarge` | 16sp Inter 600 / 30sp Inter 900, tabular |
| Button | `WiseType.button` | 16sp, Inter 600, on-accent |
| Nav label | `WiseType.navLabel` | 11sp, Inter 600 |

Weight 900 is used for hero numbers, screen titles and large metrics; the rest is
600 or 500/400. Numeric fields use tabular figures.

## Shape and spacing

* Cards: 28dp radius (`radiusXl`); inputs 14dp; rows 20dp; pills/text buttons 999dp.
* 4dp spacing grid; 20dp screen margin; 20dp card padding; 48dp minimum touch targets.
* Scrollable tabs reserve 112dp bottom padding for the floating navigation.
* Charts use thin capsule bars (4–16dp wide) with sparse real-text axes and a dashed
  goal line, no heavy gridlines.

## Floating pill navigation

A custom `FloatingNavBar` shared by the five tab destinations.

* 72dp tall, fully rounded, frosted dark glass with hairline border and ambient shadow.
* Floats 16dp from each side and 14dp above the bottom edge plus the system
  navigation inset.
* Five destinations: **Today, Run, Workouts, Progress, Settings** — 24dp icon plus a
  label, labels always visible; inactive items use secondary text and clear glass.
* The active item sits in an amber pill with on-accent icon/label; the highlight
  slides between items (duration zero under reduced motion).
* Every item has a semantic label, selected state and at least 48dp target.
* Pushed screens (Steps detail, New/Edit workout, Goals, Run) do not include the nav.
* At 360dp with 1.3× font scale the five labels remain visible and unclipped.

## Screens

1. **Today** — date stepper (tonal chevrons) with caption date and heavy title, amber
   “+” action; hero glass card with the amber steps figure (tabular, count-up),
   percentage ring, goal-met status pill and a full-width “Edit steps” pill; a
   workout summary glass card (minutes in coral, count in periwinkle, progress bar);
   Recent workouts glass card; honest empty and error cards with one primary action.
2. **Run** — focused full-screen Running mode on the backdrop: header with back
   button, title and run badge; state status pill; hero glass timer card with large
   amber clock; Start/Pause/Stop actions; recovery card for interrupted runs; live
   Steps (amber) and Cadence (periwinkle) metric cards; status card; terminal summary
   (mint) or error card. The order timer → actions → recovery → metrics → status is
   unchanged, and it shows “Timer and steps only. No GPS, distance or pace.”
3. **Workouts** — heavy title, amber “+” icon button, type filter dropdown, tonal
   rows with a per-type icon circle (Running coral, Walking amber, Yoga/Stretching
   mint, Strength/Cycling periwinkle), type, date/duration/steps metadata, notes and
   a tonal Delete chip. Running rows keep exact `mm:ss` duration and step count (or
   “steps unavailable”); manual rows keep whole-minute metadata. Empty state has one
   Add action.
4. **Progress** — heavy title, pill segmented control (Day/Week/Month, amber selected
   pill), period label with tonal circular arrows; hero card with period steps in
   amber, average and amber bar chart; two half-width cards for minutes (coral) and
   workout count (periwinkle); details card for best day/active days; a seven-day
   Step history card (newest first, selected row highlighted, real empty state) with
   `View all` in its header.
5. **Settings** — grouped cards for Goals, Automatic step counting (status pill:
   Off/Active/App-open only/Unavailable with colour + text + icon, permission actions,
   battery settings), Reminders (large amber time, change time, blocked notification
   warning, test notification), Local data and a footer with “Everything stays on this
   device.” plus `Version 2.0.0`.
6. **Steps detail** — pushed screen with circular back, title, amber “+” and “Log
   steps” actions, hero card with selected date and large amber total, automatic-
   counting status card with status pill, and step history with the selected date
   highlighted. It has no floating navigation.
7. **Onboarding** — one skippable first-run screen on the backdrop: welcome, privacy
   hero card (lock icon, mint title), goals card with inputs, automatic counting card
   with switch and permission note, pinned Finish pill and Skip text action. Skip
   keeps existing values and records only that onboarding was shown; Finish validates
   and saves the shown goals and the opt-in choice.
8. **New/Edit workout** — circular back, title, labelled fields (Type, Date, Duration,
   Notes), recorded-run card (mint metrics on hero surface), pinned Save pill, tonal
   destructive Delete when editing, and read-only exact Running duration/steps when
   editing a recorded run.
9. **Goals** — one card per goal with an overline label, large tabular value coloured
   per goal (amber steps / coral minutes) between tonal minus and amber plus circular
   steppers, error caption, progress bar with today’s real percentage, the caption
   that past days keep their records, and a pinned Save goals pill.

## Accessibility and resilience

* 48dp minimum touch targets for navigation, steppers, back/close and icon actions;
  labels are associated with inputs.
* Colour is never the only signal: status uses a pill with text (and icon where
  relevant), progress uses numbers and bars, and chart values are summarised.
* Content descriptions cover steps, dates, Running timer/steps/cadence, chart summaries
  and destructive actions. The steps ring is decorative to TalkBack; the text carries
  the value.
* Running announces state changes (started, paused, resumed, interrupted, saved) and
  uses plurals for cadence. Steps/Cadence show an em dash plus “unavailable” when there
  is no valid value.
* Forms use `adjustResize`; the workout editor and goals screen keep their back action
  reachable. Cards and rows use flexible layouts and `FittedBox` for large values so
  1.5×–2.0× text scale does not overflow.
* Automated checks cover 360dp/1.3× layouts, contrast tokens, nav label autosizing,
  chart accessibility summaries, and 48dp actions. Full TalkBack, reduced-motion, RTL
  and physical-device audits are still **NOT RUN**. Golden PNGs under
  `flutter/test/shared/goldens/` predate the dark palette and must be regenerated
  with `flutter test --update-goldens` on a host where the Flutter test runner is
  allowed to execute.

## Motion

* Press feedback: scale 0.97 for 90ms.
* The steps ring fills once on load (about 800ms, decelerate) and the figure counts up.
* The nav highlight slides (about 220ms); screens cross-fade (about 250ms).
* Running's terminal summary/error card is scrolled into view immediately, with no
  smooth-scroll animation.
* **Reduce motion:** the system animator duration scale is checked; when it is 0 the
  count-up, ring fill and slide are skipped and final values appear immediately. The
  Running saving spinner is also hidden at scale 0.

## Legacy native Android app (not restyled)

The Compose app under `Fitness tracker/app/` still uses its light lime/sage
resource names (`res/values/colors.xml`: `primary #9FE870`, `canvas_soft #E8EBE6`,
`ink #0E0F0C`, `accent_cyan #0B7FA6`, `accent_orange #B85F14`, etc.) and the older
24dp-radius light cards. The Flutter redesign above supersedes it for the Flutter
client only; the native app keeps working unchanged.

## Notes on scope

* Running deliberately has no distance, pace, route, GPS or calorie UI.
* Workout details are shown by the New/Edit screen rather than a separate screen.
* Goal steppers are view-only UI logic; the save path and validation are unchanged.
* Inter at 900 is the display face; no proprietary font is redistributed.
* Physical-device visual checks and a full TalkBack audit remain outstanding — see
  [testing.md](testing.md).
