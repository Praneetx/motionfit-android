#!/usr/bin/env python3
"""Builds test/fixtures/room_v3_fitness_tracker.db from the native Room v3 schema.

The fixture mimics a real Android install that Room had created and populated
before the Flutter upgrade, so tests can prove the drift database opens the
exact same file layout without data loss.
"""
import json
import os
import sqlite3
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SCHEMA = os.path.join(
    ROOT,
    "app",
    "schemas",
    "io.github.praneetx.motionfit.database.MotionfitDatabase",
    "3.json",
)
OUT = os.path.join(
    os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
    "test",
    "fixtures",
    "room_v3_fitness_tracker.db",
)


def main() -> int:
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    if os.path.exists(OUT):
        os.remove(OUT)
    schema = json.load(open(SCHEMA, encoding="utf-8"))["database"]
    db = sqlite3.connect(OUT)
    cur = db.cursor()
    for entity in schema["entities"]:
        table = entity["tableName"]
        cur.execute(entity["createSql"].replace("${TABLE_NAME}", table))
        for index in entity.get("indices", []):
            cur.execute(index["createSql"].replace("${TABLE_NAME}", table))
    for query in schema.get("setupQueries", []):
        cur.execute(query)

    created = "2026-07-10T08:15:00"
    updated = "2026-07-11T19:42:10"

    cur.executemany(
        "INSERT INTO daily_steps (activity_date, steps, source, last_raw_sensor, "
        "created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)",
        [
            ("2026-07-10", 4321, "sensor", 123456, created, updated),
            ("2026-07-11", 2500, "manual", None, created, updated),
        ],
    )
    cur.executemany(
        "INSERT INTO workouts (workout_type, workout_date, duration_minutes, "
        "duration_seconds, step_count, notes, created_at, updated_at) "
        "VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
        [
            ("Walking", "2026-07-10", 30, None, None, "Morning walk", created, updated),
            ("Running", "2026-07-11", 12, 700, 1500, None, created, updated),
        ],
    )
    cur.execute(
        "INSERT INTO fitness_goals (id, daily_step_goal, daily_workout_minutes_goal, "
        "updated_at) VALUES (1, 9000, 45, ?)",
        (updated,),
    )
    cur.executemany(
        "INSERT INTO app_settings (setting_key, setting_value) VALUES (?, ?)",
        [
            ("reminder_enabled", "true"),
            ("reminder_hour", "7"),
            ("reminder_minute", "30"),
            ("auto_steps_enabled", "true"),
            ("onboarding_completed", "true"),
        ],
    )
    cur.execute("PRAGMA user_version = 3")
    db.commit()
    cur.execute("PRAGMA integrity_check")
    result = cur.fetchone()[0]
    db.close()
    if result != "ok":
        print("integrity_check failed: " + result, file=sys.stderr)
        return 1
    print("Wrote " + OUT)
    return 0


if __name__ == "__main__":
    sys.exit(main())
