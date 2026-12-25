# Bundled exercise catalog

The Strength Training editor can name one exercise from a bundled library.
This page records where that data comes from and what ships with the app.

## Source

The catalog is a trimmed copy of the MIT-licensed metadata from
[hasaneyldrm/exercises-dataset](https://github.com/hasaneyldrm/exercises-dataset)
(the exercise data layer of the LogPress app). Only the MIT-licensed text and
fields are bundled; **no images or GIFs ship with MotionFit** because the
repository's media is © Gym visual and requires a separate license.

Bundled file: `app/src/main/assets/exercises.json`

* 1,324 exercises, sorted by name
* per exercise: `id`, `name`, `bodyPart`, `target`, `secondaryMuscles`,
  `equipment`, `steps` (English how-to list)
* ≈ 850 KB

The trim script used to produce it (`dataset-tools/trim_exercises.py`, kept
next to the app in the workspace) reads the upstream `data/exercises.json`,
keeps the fields above and drops translations, media paths and attribution
strings.

## Loading

`ExerciseCatalog` (package `io.github.praneetx.motionfit.exercises`) parses the
asset once per process, lazily, on a background thread; the picker and the
editor both use it. The database never stores catalog content except the
`workouts.exercise_id` / `workouts.exercise_name` pair described in
[database.md](database.md), so changing the asset in a later release cannot
corrupt existing workout rows; unknown ids simply stop resolving steps.

## Attribution

The MIT license covers code, tooling and dataset structure of the upstream
repository. Keep the upstream project's license notice with any redistribution
of the data (see `NOTICE-exercises.md` at the repo root).
