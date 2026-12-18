# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Privacy-minded everyday movers on Android and iOS who want a simple, private
record of their daily movement — steps, workouts and runs — on their own phone.
They are not athletes and do not want a coach, a social feed or a subscription;
they want to open the app, see how today is going against their goals, log a
workout or a run, and trust that the numbers are honest and stay on the device.

## Product Purpose

Motionfit is an offline-first fitness tracker. It counts daily steps (manually
or optionally from the device step counter), logs workouts, records runs with a
timer and live step count, tracks a daily step goal and workout-minutes goal,
and shows progress across day, week and month.

Success means the user can keep a dependable personal movement record with no
account, no server and no internet permission. The product is intentionally
small: every feature must work fully offline and must never fabricate data.

## Positioning

A fitness tracker that asks for no account, no cloud and no network permission.
Everything lives in one local SQLite database on the device, and the UI tells
the truth about what it can measure: timer-only runs show `—` for steps and
cadence instead of estimates, and tracking status shows the real state
(`Active`, `App-open only`, `Unavailable`, `Off`) rather than a reassuring
guess.

## Operating Context

- Used in everyday life: quick check-ins on Today, logging a workout after the
  fact, a timed run, reviewing the week or month in Progress, and occasional
  settings changes (goals, reminder, automatic step counting, clear all data).
- Phones are often offline; the app ships with no internet permission in release
  builds and no network, analytics, crash-reporting or advertising SDKs.
- Automatic step counting is opt-in and depends on hardware and OS policy
  (`TYPE_STEP_COUNTER` + foreground service on Android; `CMPedometer`
  app-active only on iOS).
- The Flutter app (`flutter/`, version 2.0.0+3) is the current product on
  Android and iOS. The legacy native Android app (`app/`, 2.0.0) is kept only
  until parity sign-off, then removed.

## Capabilities and Constraints

Available:

- Five-destination navigation: Today, Run, Workouts, Progress, Settings (with
  Steps, Goals, Onboarding and Workout edit as detail routes).
- Today dashboard: steps ring, workout time, workout count, recent workouts.
- Steps detail: selected-day total, manual entry/calibration, history, tracking
  status.
- Optional automatic daily step counting from the device step counter.
- Running mode: monotonic timer, live steps, rolling cadence, pause/resume, stop
  confirmation and recovery after process death; timer-only when the sensor is
  unavailable.
- Workout logging: add, view, edit, delete, filter by type.
- Daily step goal and daily workout-minutes goal with progress and percentages.
- Progress summaries for day / week / month with charts and seven-day step
  history.
- Skippable first-run onboarding with privacy and permission education.
- Optional daily reminder (local notification); confirmed "clear all data".
- Accessibility/layout checks at 360dp and 1.3× font scale in automated tests.

Explicitly not included (do not add without a product decision):

- GPS, routes, distance, pace or calorie estimation.
- Accounts, sign-in, cloud sync, analytics, crash reporting or any network
  request; release builds declare no `INTERNET` permission on Android.
- HealthKit / Health Connect integration, wearables or social features.
- Fabricated or estimated metrics; missing sensor data is shown as unavailable.

Constraints:

- Data lives in one local SQLite database (`fitness_tracker.db`, schema v3, five
  tables) whose path and schema are unchanged from native 2.0.0 on Android.
- Android permissions are limited to optional features: notifications, activity
  recognition, boot-completed reminder rescheduling, foreground service. No
  location permission. iOS declares only motion usage.
- iOS automatic step counting works only while the app is active.
- The app is English-only today; localisation/RTL, tablet/landscape layouts and
  a full TalkBack/VoiceOver audit are planned, not done.
- Name and package: Motionfit, `io.github.praneetx.motionfit`.

## Brand Commitments

- Product name: Motionfit. Never label screens or features with another
  product's name (including design references).
- Voice: plain, calm, honest and specific. Explain limits rather than hide them
  (for example why automatic counting is off, or that a manual total replaces the
  sensor total for the day).
- Destructive actions (delete workout, discard run, clear all data) always ask
  for explicit confirmation.
- Existing design system docs: `docs/ui-design.md` (Flutter) and
  `docs/migration/DECISIONS.md`.

## Evidence on Hand

- `README.md` — product overview, features, constraints, build/test commands.
- `PRIVACY.md` — privacy policy draft matching the offline-only claims.
- `docs/v2-spec.md`, `docs/v2-plan.md` — approved V2 contract and decisions.
- `docs/architecture.md`, `docs/database.md`, `docs/limitations.md`,
  `docs/testing.md`, `docs/setup.md`, `docs/ui-design.md`.
- `docs/migration/` — inventory, decisions and parity matrix for the Flutter
  migration.
- `CHANGELOG.md`, `CONTRIBUTING.md`.
- No testimonials, pricing, user research data or marketing claims exist; do not
  fabricate them.

## Product Principles

1. **Offline and private by default.** No account, no server, no network
   permission; any feature that would need the internet is out of scope.
2. **Honest numbers.** Never invent, estimate or backfill data. Missing sensors,
   denied permissions and interrupted runs are shown as they are, with a clear
   next step.
3. **Small and dependable.** Five destinations and a short list of capabilities;
   prefer making the core loop (see today, log, run, review, adjust) fast and
   trustworthy over adding features.
4. **User stays in control.** Automatic tracking is opt-in, destructive actions
   are confirmed, and manual entries explicitly calibrate rather than quietly
   fight the sensor.
5. **Accessible and resilient.** Every screen works at small widths and large
   text sizes, with semantic labels, 48dp targets and states that do not rely on
   colour alone.

## Accessibility & Inclusion

- Target: WCAG AA contrast for text and controls; 48×48 dp touch targets;
  support dynamic type (verified to 1.5× on key screens); respect reduced-motion
  settings; custom-painted visuals carry `Semantics` labels.
- Automated accessibility/layout checks cover key screens at 360dp and 1.3× font
  scale. A full TalkBack/VoiceOver audit and localisation/RTL remain planned work
  and are known gaps — do not claim they are complete.
