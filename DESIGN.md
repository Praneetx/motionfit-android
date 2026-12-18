---
name: Motionfit Design System
description: The Night Track — a single dark, calm, precise visual system for Motionfit, the offline step and workout tracker. Deep blue-charcoal ground, stepped tonal surfaces, one warm amber lamp for primary action and step progress, and measured metric hues for workout minutes, workout count, and status.
colors:
  midnight-ink: "#0A0E13"
  slate-shadow: "#131A22"
  slate-raised: "#1A232E"
  slate-top: "#232F3D"
  hero-navy: "#182230"
  hairline-slate: "#2A3644"
  chalk-white: "#F3F6FA"
  mist-gray: "#A9B4C4"
  dusk-gray: "#8795A8"
  track-lamp-amber: "#FFB454"
  lamp-ink: "#1A1206"
  lamp-glow: "#FFD08A"
  amber-shade: "#3B2B15"
  amber-track: "#8A6B3C"
  amber-veil: "#80FFB454"
  ember-coral: "#FF7F6E"
  lane-periwinkle: "#93A9FF"
  signal-mint: "#3ED8B5"
  mint-shade: "#12332E"
  caution-yellow: "#FFD166"
  false-start-red: "#FF6B81"
  red-shade: "#3A1A22"
typography:
  hero:
    fontFamily: "Inter"
    fontSize: "68px"
    fontWeight: 900
    lineHeight: 1
    letterSpacing: "-2.04px"
    fontFeature: "tnum"
  metric-hero:
    fontFamily: "Inter"
    fontSize: "64px"
    fontWeight: 900
    lineHeight: 1
    letterSpacing: "-1.92px"
    fontFeature: "tnum"
  screen-title:
    fontFamily: "Inter"
    fontSize: "34px"
    fontWeight: 900
    lineHeight: 1.1
    letterSpacing: "-0.85px"
  section-title:
    fontFamily: "Inter"
    fontSize: "20px"
    fontWeight: 600
    letterSpacing: "-0.24px"
  section-title-compact:
    fontFamily: "Inter"
    fontSize: "18px"
    fontWeight: 600
    letterSpacing: "-0.22px"
  timer:
    fontFamily: "Inter"
    fontSize: "38px"
    fontWeight: 900
    lineHeight: 1
    letterSpacing: "-1.14px"
    fontFeature: "tnum"
  card-title:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 600
  body:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.35
  body-strong:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 600
    lineHeight: 1.3
  secondary:
    fontFamily: "Inter"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.35
  caption:
    fontFamily: "Inter"
    fontSize: "12px"
    fontWeight: 500
    letterSpacing: "0.2px"
  overline:
    fontFamily: "Inter"
    fontSize: "12px"
    fontWeight: 600
    letterSpacing: "0.8px"
  metric-large:
    fontFamily: "Inter"
    fontSize: "30px"
    fontWeight: 900
    lineHeight: 1.05
    letterSpacing: "-0.6px"
    fontFeature: "tnum"
  stat-metric:
    fontFamily: "Inter"
    fontSize: "34px"
    fontWeight: 900
    lineHeight: 1.05
    letterSpacing: "-0.6px"
    fontFeature: "tnum"
  metric-compact:
    fontFamily: "Inter"
    fontSize: "28px"
    fontWeight: 900
    lineHeight: 1.05
    letterSpacing: "-0.56px"
    fontFeature: "tnum"
  metric-small:
    fontFamily: "Inter"
    fontSize: "24px"
    fontWeight: 900
    lineHeight: 1.05
    letterSpacing: "-0.48px"
    fontFeature: "tnum"
  ring-percent:
    fontFamily: "Inter"
    fontSize: "18px"
    fontWeight: 900
    lineHeight: 1
    letterSpacing: "-0.2px"
    fontFeature: "tnum"
  metric:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 600
    fontFeature: "tnum"
  unit:
    fontFamily: "Inter"
    fontSize: "13px"
    fontWeight: 600
  label:
    fontFamily: "Inter"
    fontSize: "14px"
    fontWeight: 600
  pill-label:
    fontFamily: "Inter"
    fontSize: "12px"
    fontWeight: 600
  button:
    fontFamily: "Inter"
    fontSize: "16px"
    fontWeight: 600
    letterSpacing: "0.1px"
  nav-label:
    fontFamily: "Inter"
    fontSize: "11px"
    fontWeight: 600
    letterSpacing: "0.1px"
  bare-number-input:
    fontFamily: "Inter"
    fontSize: "32px"
    fontWeight: 900
    letterSpacing: "-0.6px"
    fontFeature: "tnum"
rounded:
  sm: "10px"
  md: "14px"
  lg: "20px"
  xl: "28px"
  pill: "999px"
spacing:
  xxs: "2px"
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  xxl: "32px"
  xxxl: "48px"
  screen-margin: "20px"
  card-padding: "20px"
  touch-min: "48px"
components:
  button-primary:
    backgroundColor: "{colors.track-lamp-amber}"
    textColor: "{colors.lamp-ink}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: "12px 24px"
    height: "48px"
  button-secondary:
    backgroundColor: "{colors.slate-top}"
    textColor: "{colors.chalk-white}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: "12px 24px"
    height: "48px"
  button-tertiary:
    backgroundColor: "transparent"
    textColor: "{colors.chalk-white}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: "12px 24px"
    height: "48px"
  button-destructive:
    backgroundColor: "{colors.red-shade}"
    textColor: "{colors.false-start-red}"
    typography: "{typography.button}"
    rounded: "{rounded.pill}"
    padding: "12px 24px"
    height: "48px"
  icon-button-tonal:
    backgroundColor: "{colors.slate-raised}"
    textColor: "{colors.chalk-white}"
    rounded: "{rounded.pill}"
    size: "48px"
  icon-button-accent:
    backgroundColor: "{colors.track-lamp-amber}"
    textColor: "{colors.lamp-ink}"
    rounded: "{rounded.pill}"
    size: "48px"
  status-pill:
    backgroundColor: "{colors.mint-shade}"
    textColor: "{colors.signal-mint}"
    typography: "{typography.pill-label}"
    rounded: "{rounded.pill}"
    padding: "4px 12px"
  card:
    backgroundColor: "{colors.slate-shadow}"
    rounded: "{rounded.xl}"
    padding: "{spacing.card-padding}"
  card-hero:
    backgroundColor: "{colors.hero-navy}"
    rounded: "{rounded.xl}"
    padding: "{spacing.card-padding}"
  input:
    backgroundColor: "{colors.slate-raised}"
    textColor: "{colors.chalk-white}"
    typography: "{typography.body-strong}"
    rounded: "{rounded.md}"
    padding: "12px 16px"
---

# Design System: Motionfit

## Overview

**Creative North Star: "The Night Track"**

Motionfit is a running track at night: an almost-black blue-charcoal ground, a few stepped slate surfaces that separate content by tone alone, and a small number of lamps that actually mean something. The amber lamp marks where to act and how far the day's steps have come; coral times the minutes; periwinkle counts the workouts; mint confirms; red stops a mistake. Everything else stays quiet.

The voice is calm, precise, and quietly confident. The interface is an honest ledger, not a cheerleader: every number is set in tabular figures, unavailable data prints an em dash, and progress never visually overshoots its goal even when the underlying value does. Surfaces are soft and pill-leaning, corners are generous, and touch is acknowledged with a small, quick press-scale rather than a ripple.

The explicit anti-reference is the legacy light lime/sage theme from the old Compose app — pale canvas, lime primary, ink text. It must not return in any form, including as an alternate theme. Motionfit ships one dark theme for every screen and every platform; platform conventions (Material 3 on Android, iOS back gestures and safe areas) are honoured through behaviour and spacing, not by adopting a second look.

**Key Characteristics:**
- Single dark theme on a deep blue-charcoal ground (Midnight Ink #0A0E13) with a four-step tonal surface ladder and zero decorative shadows.
- One warm amber accent (Track Lamp Amber #FFB454) reserved for primary action and step progress; metric hues are semantic, never decorative.
- Inter in exactly three weights (400 / 600 / 900), bundled offline, with tabular figures and negative tracking on every scoreboard number.
- Card surfaces are flat, tonal, and generously rounded (28px), with selection and state carried by pills (999px) and 14–20px control radii.
- Selective frosted glass is used only for focal hero panels and the floating pill navigation bar.
- Every control is at least 48×48dp, every gap derives from a 4dp grid, and colour is always paired with a number, icon, or label.

## Colors

The palette is a dark, restrained instrument panel: almost everything is a blue-tinted charcoal or a cool gray, and saturated colour appears only where it communicates a value, a state, or the single next action.

### Primary
- **Track Lamp Amber** (`track-lamp-amber`, #FFB454): the one primary accent. Primary buttons, the active pill and icon in the floating nav, step ring progress, step goal progress bars, focused input borders and cursor, selected-row emphasis, the default bar-chart colour, and accented icon buttons. Token alias in code: `WiseColors.accent`.
- **Lamp Ink** (`lamp-ink`, #1A1206): text and icon colour on amber fills and the active switch thumb. Never used on dark surfaces as a foreground tint.
- **Lamp Glow** (`lamp-glow`, #FFD08A): inverse primary — the brighter amber used for on-amber accents and the step-ring arc-tip marker lightened toward white.
- **Amber Shade** (`amber-shade`, #3B2B15): primary container, soft amber-tinted fills.
- **Amber Track** (`amber-track`, #8A6B3C): the unfilled track of the step ring — a darkened, desaturated amber that keeps the ring's identity visible at rest while clearing 3:1 against both card surfaces (3.24:1 on Hero Navy #182230, 3.55:1 on Slate Shadow #131A22) so the 0% ring still reads as a ring.
- **Amber Veil** (`amber-veil`, #80FFB454): 50% amber; dashed goal lines on charts.

### Secondary
- **Ember Coral** (`ember-coral`, #FF7F6E): workout minutes. Minutes goal values and progress, the Running workout-type icon, the minutes bar chart, the minutes hero value on Progress. Token alias: `WiseColors.minutes`.
- **Lane Periwinkle** (`lane-periwinkle`, #93A9FF): workout count. Count hero values, Strength Training and Cycling workout-type icons, the default line-chart colour. Token alias: `WiseColors.count`.
- **Signal Mint** (`signal-mint`, #3ED8B5): confirmed positive state — goal-met status pills and positive status text — plus Yoga and Stretching workout-type icons. Token alias: `WiseColors.positive`.
- **Mint Shade** (`mint-shade`, #12332E): soft mint surface behind positive status.

### Tertiary
- **Caution Yellow** (`caution-yellow`, #FFD166): warning-tier status only. It is deliberately distinct from Track Lamp Amber and must never be swapped in for it. Token alias: `WiseColors.warning`.
- **False Start Red** (`false-start-red`, #FF6B81): error and destructive meaning — error text and borders, destructive buttons, delete controls, error status. Token alias: `WiseColors.negative`.
- **Red Shade** (`red-shade`, #3A1A22): soft destructive surface behind destructive buttons and delete pills.

### Neutral
- **Midnight Ink** (`midnight-ink`, #0A0E13): app background — scaffold, canvas, and the ground of the glass backdrop. Token alias: `WiseColors.bg`.
- **Slate Shadow** (`slate-shadow`, #131A22): standard card surface (`WiseCard`, `StatCard`). Token alias: `WiseColors.surface`.
- **Slate Raised** (`slate-raised`, #1A232E): raised surface — text field and dropdown fills, workout rows, tonal icon buttons, selected history rows, dialogs. Token alias: `WiseColors.surfaceRaised`.
- **Slate Top** (`slate-top`, #232F3D): highest flat tonal surface — secondary buttons, progress-bar tracks, inactive switch tracks, the circular chevron badge in dropdowns, snackbar pills. Token alias: `WiseColors.surfaceTop`.
- **Hero Navy** (`hero-navy`, #182230): flat fill for hero cards that do not use glass. Token alias: `WiseColors.heroSurface`.
- **Hairline Slate** (`hairline-slate`, #2A3644): 1px borders on inputs, tonal icon buttons, dropdowns, and dividers. Token alias: `WiseColors.hairline`.
- **Chalk White** (`chalk-white`, #F3F6FA): primary text. Never pure white. Token alias: `WiseColors.textPrimary`.
- **Mist Gray** (`mist-gray`, #A9B4C4): secondary text, body copy, default icon colour, switch inactive thumb. Token alias: `WiseColors.textSecondary`.
- **Dusk Gray** (`dusk-gray`, #8795A8): muted text — captions, chart axis labels, helper text, stat-card labels, unit text. Token alias: `WiseColors.textMuted`.

### Named Rules

**The One Lamp Rule.** Track Lamp Amber (#FFB454) is reserved for the single primary action on a surface and for step-progress figures; never use amber for decoration, body text, a second competing button, or as a substitute for Caution Yellow (#FFD166).

**The One Meaning Rule.** Each saturated hue carries exactly one meaning app-wide: Ember Coral (#FF7F6E) is workout minutes, Lane Periwinkle (#93A9FF) is workout count, Signal Mint (#3ED8B5) is positive/confirmed, False Start Red (#FF6B81) is error/destructive. Never repurpose a metric hue as decoration or as a generic highlight.

**The Ink-First Rule.** Colour never carries meaning alone: every progress fill, status pill, chart series, and workout-type icon is paired with a number, text label, or glyph, and every coloured pairing clears the AA floor (measured: primary text 16.2:1, secondary 8.35:1, muted 5.2–5.75:1, amber-on-slate 9.94:1, ink-on-amber 10.5:1, coral 7.1:1, periwinkle 7.8:1, mint 9.8:1, red-on-raised 5.8:1, Amber Track non-text on card surfaces 3.24–3.55:1). Chart goal lines are always dashed Amber Veil and always carry a visible "Goal N" legend beside a dashed swatch, so the reference line is never colour- or context-only.

## Typography

The type voice is a scoreboard announcer: quiet regular copy, steady semibold labels, and bold tabular numerals with tight negative tracking whenever a figure is the point of the card. Inter is bundled with the app in weights 400, 600, and 900 only; nothing is fetched at runtime. Sizes below are logical pixels (Flutter `sp`) and scale with the user's system text size.

- **Hero** (`hero`, 68px / 900, line-height 1.0, tracking −2.04px, tabular): the one giant figure on a surface, such as the step count on a full-bleed hero panel.
- **Screen Title** (`screen-title`, 34px / 900, line-height 1.1, tracking −0.85px): the large top-left title of every root screen ("Today", "Run", "Workouts", "Progress", "Settings"). The Today heading is date-aware: "Today", "Yesterday", or the full weekday name for older dates, wrapped in `FittedBox(scaleDown)` so it shrinks instead of wrapping.
- **Section Title** (`section-title`, 20px / 600, tracking −0.24px): section headers inside a screen (`SectionHeader`) and the title line of an empty state.
- **Section Title Compact** (`section-title-compact`, 18px / 600, tracking −0.22px): the period label between the chevrons on Progress, and compact group headings.
- **Card Title** (`card-title`, 16px / 600): titles inside cards and the label line of a switch row.
- **Body Strong** (`body-strong`, 16px / 600, line-height 1.3): input text, dropdown values, row titles, list item names.
- **Body** (`body`, 16px / 400, line-height 1.35): prose copy and paragraph text in Mist Gray.
- **Secondary** (`secondary`, 14px / 400, line-height 1.35): supporting sentences, labels beside controls, empty-state guidance.
- **Label** (`label`, 14px / 600): button-adjacent labels and inline emphasis.
- **Pill Label** (`pill-label`, 12px / 600): the single-line label inside status pills, tinted to the status hue.
- **Button** (`button`, 16px / 600, tracking +0.1px): all button labels, set in Lamp Ink on amber; may wrap to two lines (ellipsized beyond) before the button grows taller.
- **Caption** (`caption`, 12px / 500, tracking +0.2px): metadata lines, helper text, notes, floating-field labels.
- **Overline** (`overline`, 12px / 600, tracking +0.8px): small all-caps-style headings such as stat-card labels, in Dusk Gray.
- **Metric Large** (`metric-large`, 30px / 900, line-height 1.05, tracking −0.6px, tabular): card metrics — the step count in the stat card, numbers in history rows, test values.
- **Stat Metric** (`stat-metric`, 34px / 900, line-height 1.05, tracking −0.6px, tabular): the `StatCard` value.
- **Metric Compact** (`metric-compact`, 28px / 900, line-height 1.05, tracking −0.56px, tabular): the workout minutes and workout count pair on Today and the two-up workout chart cards on Progress.
- **Metric Small** (`metric-small`, 24px / 900, line-height 1.05, tracking −0.48px, tabular): secondary numeric figures in tight two-up cards and the running-screen step/cadence readouts.
- **Metric Hero** (`metric-hero`, 64px / 900, line-height 1.0, tracking −1.92px, tabular): the giant today's-steps figure on the Today hero card and the steps-this-period figure on Progress, wrapped in `FittedBox(scaleDown)`.
- **Timer** (`timer`, 38px / 900, line-height 1.0, tracking −1.14px, tabular): the elapsed-time clock on the Run screen.
- **Ring Percent** (`ring-percent`, 18px / 900, line-height 1.0, tracking −0.2px, tabular): the percentage centred inside the 220px step ring.
- **Metric** (`metric`, 16px / 600, tabular): inline numeric figures that need to align with neighbouring numbers.
- **Unit** (`unit`, 13px / 600): unit labels ("steps", "min") set in Dusk Gray next to a large numeral.
- **Nav Label** (`nav-label`, 11px / 600, tracking +0.1px): the five floating-nav labels; clamped to a 1.15× text-scale ceiling and wrapped in `FittedBox(scaleDown)` so they never wrap or collide.
- **Bare Number Input** (`bare-number-input`, 32px / 900, tracking −0.6px, tabular): large editable numerals on numeric entry fields.

### Named Rules

**The Scoreboard Rule.** Any number that is the point of a card is set at weight 900 with tabular figures and negative tracking (`metric-large`, `hero`, or `bare-number-input`); its unit sits beside it in `unit` (13px / 600) Dusk Gray, and its context (time range, target) stays in `caption` or `overline`.

**The Three-Weight Rule.** Inter appears in exactly three weights: 400 for reading text, 600 for labels, titles, and inline metrics, 900 for heroes and screen titles. Never request or synthesize any other weight.

**The Ellipsis Rule.** Labels and metadata on compressed rows use single-line ellipsis (`maxLines: 1`, `TextOverflow.ellipsis`) and may never wrap into a layout that pushes a 48dp target off-screen; body sentences may wrap, numbers may not.

## Layout

The layout is a single-column, thumb-first phone composition. Content scrolls vertically inside a 20px outer gutter; cards stack with 8–16px vertical rhythm that grows between groups, and the floating navigation pill hovers above the content rather than occupying a docked bar.

- **Grid**: every spacing value comes from the 4dp scale — `xxs` 2, `xs` 4, `sm` 8, `md` 12, `lg` 16, `xl` 24, `xxl` 32, `xxxl` 48 (px).
- **Screen frame**: 20px side margins on phones (`screen-margin` via `wiseScreenPadding`), 20px inner card padding (`card-padding`), content top inset respects the safe area; scrollable pages leave room for the floating nav. On expanded widths the side gutters grow so the content column never exceeds 640px (`maxContentWidth`) and stays centred.
- **Floating navigation**: a 72px-tall pill, inset 16px from each side edge and 14px above the bottom safe area; always above content, never full-width. On expanded widths the pill caps at 560px (`navMaxWidth`) and centres.
- **Navigation clearance**: scrollable tab roots reserve 112px of bottom content padding (`navContentPadding`) so the last card clears the floating nav.
- **Touch**: every interactive element is at least 48×48dp (`touch-min`); list rows are at least 64px tall (`rowHeight`); tonal icon buttons are 48×48 circles.
- **Cards**: full-width single-column stacks; two-up metric cards share the row as equal halves with 12px gap; two-up titles may wrap to two lines (ellipsized beyond) while large numerals and single-line labels scale down via `FittedBox(scaleDown)`.
- **Responsive posture**: designed portrait-first for phones from 360px wide; verified at 360dp with 1.3× and 1.5× text scale, at 2.0× text scale on a 1080×2400 phone, and on expanded widths at 800×1280dp portrait and 1280×800dp landscape (density 160), where the same phone composition sits in a centred 640dp column under a centred 560dp nav. A rail or two-pane tablet composition is not yet defined — do not invent multi-column layouts ad hoc.
- **Overlays**: dialogs are centred cards of Slate Raised (#1A232E) with 28px corners; sheets and snackbars use pill/toast styling over the content rather than pushing layout.

### Named Rules

**The 4dp Rhythm Rule.** Every padding, gap, and margin derives from the 4dp scale (2 / 4 / 8 / 12 / 16 / 24 / 32 / 48px) with a 20px screen gutter and 20px card padding; never introduce arbitrary spacing values.

**The Thumb-First Rule.** No tap target is smaller than 48×48dp, including icon buttons, chevrons, delete actions, and switch rows; grow the padding or wrap the control rather than shrinking the hit area.

**The Air-Above-The-Bar Rule.** Every scrollable tab surface reserves 112px of bottom padding so no card, row, or button can hide beneath the 72px floating navigation pill.

**The Centered-Column Rule.** On expanded widths the phone composition is never stretched: `wiseScreenPadding` widens the side gutters to hold the content column at 640px (`maxContentWidth`) and the floating nav caps at 560px (`navMaxWidth`), both centred; text sizing and card proportions stay those of the phone layout.

## Elevation & Depth

Elevation in Motionfit is surface tone, never a drop shadow. Standard content steps through four flat neutrals: Midnight Ink (#0A0E13) ground → Slate Shadow (#131A22) cards → Slate Raised (#1A232E) inputs, rows, and dialogs → Slate Top (#232F3D) controls and tracks. A standard `WiseCard` is a clipped, 28px-radius ColoredBox with no border and no shadow.

Selective glass is the one exception, used for focal surfaces only. `GlassSurface` / `GlassCard` lay a translucent gradient over a blurred backdrop (`BackdropFilter`), inside a 28px or pill clip, with a hairline border and a 1px top-edge highlight line; a wide, soft ambient shadow lifts the panel off the ground. Three presets exist in `WiseGlassTokens`:

- **Surface glass** — top `#EB1C2633` → bottom `#E6111821`, border `#14FFFFFF`, blur σ 20. Standard glass cards when a surface needs focal treatment.
- **Hero glass** — top `#F2253447` → bottom `#EB111925`, border `#24FFFFFF`, blur σ 20. Focal hero panels (e.g. the step-ring panel).
- **Nav glass** — top `#F218212D` → bottom `#EB0C121A`, border `#26FFFFFF`, blur σ 30. The floating navigation pill only.
- **Highlight** `#1FFFFFFF` (one shared token, applied directly as the 1px top-edge light catch on hero and nav glass — inset by the corner radius so it never cuts the rounded edge).
- **Ambient shadow** `#4D000000` at blur 28 and offset Y 12 → `0 12px 28px rgba(0, 0, 0, 0.30)`.
- **Backdrop**: a static dark base with faint blooms (`WiseGlassBackdrop`) that give the blur something to hold: indigo `#9E1D2E50` top-left, teal `#6B12383A` bottom-right, deep amber `#80352514` bottom-left, plus a 12%-alpha Track Lamp Amber bloom top-right. The painting is static (reduced-motion friendly) and cached in a `RepaintBoundary`.

Dialogs and menus are flat tonal elevations (Slate Raised over a black scrim), not glass. Bottom sheets and snackbars sit a full tonal step above the page.

### Shadow Vocabulary
- **Ambient glass lift** (`0 12px 28px rgba(0, 0, 0, 0.30)`, Flutter `blurRadius 28`, `offsetY 12`): the only shadow in the system; carries glass panels and the floating nav above the ground.
- **Flat tonal step** (no shadow, no blur): ground → Slate Shadow → Slate Raised → Slate Top; every standard card, row, input, and dialog.

### Named Rules

**The Glass-Is-For-Focal Rule.** Glass (blur, gradient fill, hairline border, ambient lift) is reserved for hero focal panels and the floating navigation pill; standard cards, list rows, form fields, and dialogs stay flat tonal, and a whole-screen glass background is never allowed.

**The No-Line Rule.** Group and separate content with tonal surface steps and generous corners, not divider lines or outlined boxes; 1px hairlines exist only on control boundaries (inputs, dropdowns, tonal icon buttons, status pills).

**The No-Shadow Rule.** Never add drop shadows to standard cards, buttons, or text to fake hierarchy; if two surfaces need to separate, move one step up the tonal ladder or increase the gap on the 4dp scale.

## Shapes

Shapes are soft and pill-leaning: cards are oversized rounded rectangles, controls are fully rounded pills or circles, and only inputs and compact rows use the smaller intermediate radii.

- **Scale**: `sm` 10px, `md` 14px, `lg` 20px, `xl` 28px, `pill` 999px.
- **Cards and sheets** — `xl` (28px): `WiseCard`, `GlassCard`, glass hero panels, dialogs, bottom sheets.
- **List rows** — `lg` (20px): `WorkoutRow`, `StepHistoryRow`, grouped list surfaces.
- **Inputs and inline controls** — `md` (14px): `WiseTextField`, `WiseDropdownField`, switch rows.
- **Pills** — `pill` (999px): all buttons, icon buttons, status pills, progress bars, the floating nav bar, the active nav highlight, delete pills, snackbars, and switches.
- **Step ring** — a 220px circle with a 14px stroke and rounded caps. The progress arc uses the accent; the track uses Amber Track (#8A6B3C, ≥3:1 on both card surfaces so an empty ring is still legible); a small marker dot (stroke × 0.3, accent lightened toward white 60%) marks the arc tip while progress is under 99.9%; the completed ring drops the dot.
- **Charts** — thin capsule bars (4–16px wide) with fully rounded ends; line charts use a 2–3px rounded stroke; goal lines are dashed 1px in Amber Veil; each chart canvas is wrapped in a `RepaintBoundary` so animations elsewhere never repaint it.
- **Iconography** — Material rounded icon family; filled glyphs for primary actions and active navigation, outline-style in secondary controls; sizes 14 (status pill), 20 (dropdown chevron), 22 (row type icon), 24 (navigation), 26–28 (round icon buttons).

## Components

**Buttons (`WiseButton`)** are pill-shaped and tactile. All variants share: 999px radius, 48dp minimum height, 24px horizontal × 12px vertical padding, `WiseType.button` (16px / 600), and `WisePressScale` — a 0.97 scale over 90ms ease-out on press-down, zero-duration under reduced motion. No ripple: `splashFactory: NoSplash`. Labels may wrap to two lines (ellipsized beyond) and the button grows taller instead of clipping at large text scale.

- **Primary**: Track Lamp Amber background, Lamp Ink label. One per surface. Disabled: amber at 28% alpha with ink at 50%.
- **Secondary**: Slate Top background, Chalk White label. Disabled: Slate Top at 50%.
- **Tertiary**: transparent background, Chalk White label, 1px Hairline Slate outline.
- **Destructive**: Red Shade background, False Start Red label; used for confirmed-destructive actions and paired with a confirmation dialog. Disabled: Red Shade at 45%.
- **Width**: intrinsic by default; `expand` makes a button fill the available width (used for single-CTA empty states and form submits).
- **Icon buttons (`WiseIconButton`)**: 48×48 circle, 999px radius, required semantic label. Three tones: *tonal* (Slate Raised fill, Chalk White icon, 1px Hairline Slate border), *accent* (Track Lamp Amber fill, Lamp Ink icon), *ghost* (transparent fill, Mist Gray icon).

**Status pills (`StatusPill`, "chips")** are single-line pills: 4px vertical × 12px horizontal padding, `pill` radius, background = status hue at 16% alpha, 1px border = status hue at 30% alpha, a 14dp leading icon or 8dp dot in the status hue, 8px gap, label in `pill-label` (12px / 600) tinted to the status hue, ellipsized. They encode permission/sensor status (e.g. Off, Active, App-open only, Unavailable, Goal met) and always pair colour with a text label.

**Cards (`WiseCard`, `StatCard`, `GlassCard`)** are flat tonal surfaces with 28px corners and 20px padding. `WiseCard` fills with Slate Shadow. `StatCard` places an `overline` label in Dusk Gray at the top, an 8px gap, a `metric-large` value (34px override, optional value colour such as Track Lamp Amber or Ember Coral), and an optional `caption` 4px below. `GlassCard` applies the surface glass preset. Hero cards use either Hero Navy flat fill or hero glass.

**Inputs (`WiseTextField`, `WiseDropdownField`, `WiseSwitchRow`)** are filled tonal fields, never underlined. `WiseTextField`: Slate Raised fill, 14px radius, 1px Hairline Slate border, 16px × 12px content padding, `bodyStrong` text in Chalk White, amber cursor and 30%-alpha amber selection, hint in Dusk Gray, label and floating label in Mist Gray / caption, helper in Dusk Gray caption, error text in False Start Red caption. Focus: 1.6px Track Lamp Amber border. Error: 1px False Start Red border, thickening to 1.6px on focused error. Disabled: border at 40% alpha. `WiseDropdownField`: text-input-shaped, minimum 56px height, Slate Raised fill + 1px hairline, caption label above a `bodyStrong` value, trailing 28dp Slate Top circle with a 20dp chevron; opens a popup menu under the field. `WiseSwitchRow`: the whole row toggles (minimum 48px height, 14px InkWell radius, merged semantics label + toggled state); active track is Track Lamp Amber with a Lamp Ink thumb, inactive track is Slate Top with a Mist Gray thumb, no track outline.

**Floating nav (`FloatingNavBar`)** is the signature navigation surface: a 72px-tall glass pill (nav glass preset, 999px radius, 4px inner padding) inset 16px from the sides and 14px above the bottom safe area. Five destinations — Today, Run, Workouts, Progress, Settings — each a 24dp icon over an 11px / 600 label. The selected destination sits on a Track Lamp Amber pill highlight (`radiusPill`) that slides between positions over 220ms, with Lamp Ink icon and label; unselected items use Mist Gray. Items are at least 48×48dp, each exposes button + selected + label semantics, and labels are clamped to 1.15× text scale with `FittedBox(scaleDown)` so they never wrap or collide. On expanded widths the pill caps at 560px (`navMaxWidth`) and centres.

**Progress (`GoalProgressBar`, `StepRing`)**:
- `GoalProgressBar`: 10px-tall full-width capsule; Track Lamp Amber fill on a Slate Top track (colour and track are overridable per metric, e.g. Ember Coral for minutes). Fill animates over 600ms ease-out; the fill width clamps to 100% even when the goal is exceeded, while the printed percentage stays truthful. Accepts an optional semantic content description.
- `StepRing`: the app's hero data visualisation — a 220px ring with a 14px stroke, rounded caps, Track Lamp Amber progress on an Amber Track track. Progress animates over 800ms easeOutCubic. An arc-tip marker dot appears while progress is under 99.9%. The ring itself is decorative (`ExcludeSemantics`); the centred child (inside a 20% padding and `FittedBox(scaleDown)`) carries the number, with the parent providing the full semantic description ("Move progress, 87 of 260…").

**Charts (`WiseBarChart`, `WiseLineChart`)** are lightweight `CustomPaint` widgets with no chart dependency, each canvas wrapped in a `RepaintBoundary`. Bars are thin rounded capsules with sparse real-text labels under the plot in Dusk Gray caption; today's bar stays at full strength while other bars dim to 30% alpha; the goal line is dashed Amber Veil. The line chart defaults to Lane Periwinkle with the same goal line. Label text is real Flutter text below the canvas, not painted glyphs, so it scales and reads sensibly to screen readers; both carry semantic content descriptions. In the Progress steps card a visible goal legend (`Goal 8,000` beside three Amber Veil ticks) sits directly under the hero value, and the "Average per day" figure is shown only when the selected range spans more than one day — on the single-day view the average would merely repeat the hero number.

**Rows (`WorkoutRow`, `StepHistoryRow`)**:
- `WorkoutRow`: Slate Raised fill, 20px radius, 64px minimum height, 12px padding. Leading 44dp circular badge in the type hue at 16% alpha with a 22dp glyph (Running = Ember Coral, Walking = Track Lamp Amber, Yoga / Stretching = Signal Mint, Strength Training / Cycling = Lane Periwinkle). Title `bodyStrong`, meta in Mist Gray caption, optional notes in Dusk Gray caption, both up to two lines. The row opens the editor; delete is a separate 48dp-min pill in Red Shade with False Start Red label and its own semantic description.
- `StepHistoryRow`: transparent at rest, Slate Raised with 20px radius when selected, 64px minimum height, 12px padding; date in `bodyStrong`, source in caption, and the step total in `metric-large` — Chalk White at rest, Track Lamp Amber when selected.

**Empty states (`EmptyState`)** are honest and undecorated: centred `section-title`, 8px gap, one `secondary` sentence of guidance in Mist Gray, and at most one primary button 16px below when there is something to do. No illustrations, no fillers.

**Screen headers** carry a left-aligned `screen-title`; the Today tab's heading is date-aware ("Today", "Yesterday", or the full weekday name for older dates) and shrinks via `FittedBox(scaleDown)` instead of wrapping. Circular `WiseIconButton`s appear in headers only when they perform an action (back, next-day, add); no decorative circles are added to headers.

**Dialogs and snackbars**: dialogs use the dialog theme — Slate Raised background, transparent surface tint, 28px radius, `section-title` title, `secondary` content; the cancel action is text in Mist Gray, destructive confirm in False Start Red, affirmative confirm in Track Lamp Amber, all with 48dp targets and destructive actions requiring confirmation. Snackbars are Slate Top pills in Chalk White label text.

### Named Rules

**The Flat-By-Default Rule.** Standard components are flat tonal; the only elevation in the component set is the ambient lift on `GlassSurface` and the floating nav. If a component seems to need a shadow, it actually needs a tonal step or more spacing.

**The Confirm-Destructive Rule.** False Start Red (#FF6B81) is used only for true errors and destructive actions, and every destructive action (deleting a workout, resetting data) asks for confirmation in a dialog before it runs.

**The Honest-State Rule.** Each control designs default, focused, pressed, disabled, loading, empty, and error: pressed = 0.97 scale in 90ms; focused = 1.6px amber border; disabled = reduced-alpha fill, never hidden; unavailable data shows "—" rather than a zero; loading is a quiet inline indicator, hidden entirely under reduced motion.

## Do's and Don'ts

### Do:
- **Do** use Track Lamp Amber (#FFB454) with Lamp Ink (#1A1206) for at most one primary action per surface and for step-progress figures.
- **Do** derive every padding, gap, and margin from the 4dp scale (2 / 4 / 8 / 12 / 16 / 24 / 32 / 48px), with 20px screen gutters and 20px card padding.
- **Do** make every tappable control at least 48×48dp, and every list row at least 64px tall.
- **Do** set scoreboard numbers in Inter 900 with tabular figures (`metric-large` 30px, `hero` 68px, `bare-number-input` 32px) and place the unit beside them in `unit` (13px / 600) Dusk Gray.
- **Do** pair every colour-coded state with a text label, number, or icon — status pills carry both a dot/icon and a label.
- **Do** use 28px corners on cards, sheets, and dialogs; 20px on list rows; 14px on inputs and inline controls; 999px pills on buttons, chips, progress bars, and the floating nav.
- **Do** keep cards flat tonal (Slate Shadow #131A22 over Midnight Ink #0A0E13) and reserve glass for focal hero panels and the floating nav pill.
- **Do** print "—" when a value is unavailable or not measured (for example a timer-only run's steps), never a fabricated zero.
- **Do** clamp progress fills to 100% while keeping the printed percentage truthful when a goal is exceeded.
- **Do** honour reduced motion: read `MediaQuery.maybeDisableAnimationsOf` and set animation durations to zero when it is true.
- **Do** read every colour, text style, radius, and spacing from `WiseColors`, `WiseType`, `WiseDimens`, `WiseTokens`, and `WiseGlassTokens` — never literals inside feature widgets.
- **Do** keep the app fully offline: Inter 400/600/900 and all imagery are bundled assets, with no network, analytics, or ad dependencies.

### Don't:
- **Don't** reintroduce the legacy light lime/sage theme (#9FE870 primary, #E8EBE6 canvas, #0E0F0C ink) from the old Compose app in any screen, theme variant, or placeholder.
- **Don't** use amber, coral, periwinkle, mint, or red for decoration, gradients, or large filled backgrounds beyond the defined soft surfaces (Amber Shade #3B2B15, Mint Shade #12332E, Red Shade #3A1A22).
- **Don't** put drop shadows, borders, or glass blur on standard cards, list rows, or form fields.
- **Don't** add a light theme or per-screen colour overrides; Motionfit ships one dark theme.
- **Don't** use pure white (#FFFFFF) for text; primary text is Chalk White (#F3F6FA).
- **Don't** substitute Caution Yellow (#FFD166) for Track Lamp Amber (#FFB454), or repurpose False Start Red (#FF6B81) for anything other than errors and destructive actions.
- **Don't** wrap buttons in a second competing accent, or place two primary buttons on the same surface.
- **Don't** request or synthesize Inter weights other than 400, 600, and 900.
- **Don't** rely on colour alone to indicate progress, selection, or status, and don't use opacity to dim required text below the AA contrast floor.
- **Don't** let text clip or collide at large scale: scale down or ellipsize labels, and allow cards to grow instead of fixing heights.
- **Don't** add network calls, remote fonts, analytics, or ad SDKs to achieve a visual effect.
