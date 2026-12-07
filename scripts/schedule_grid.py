#!/usr/bin/env python3
"""schedule_grid.py --start 2026-12-21 --tz Europe/Berlin --slots 13:00,16:00,18:30,20:30,22:00 --per-day 5 \
                    --existing existing.csv --count 12 [--days 60]
Proposes publish times. Rules (fleet contract):
  - fill a day only while it has fewer than --per-day posts, then move to the next day
  - never move or replace an existing slot (a swap needs the owner's explicit word 'swap')
  - existing.csv has one ISO local datetime per line (e.g. 2026-12-21T13:00), optional header 'datetime'
  - say the real count: if --count cannot be placed in --days it says so, never pads
Prints one slot per line. Slots are LOCAL wall-clock in --tz; enter them in the platform's scheduler in that zone.
The default slot list is a starting grid, not a proven best time: scraped timing data was small and directional."""
import argparse, csv, datetime as dt, sys
ap = argparse.ArgumentParser()
ap.add_argument("--start", required=True); ap.add_argument("--tz", default="UTC")
ap.add_argument("--slots", default="13:00,16:00,18:30,20:30,22:00"); ap.add_argument("--per-day", type=int, default=5)
ap.add_argument("--existing"); ap.add_argument("--count", type=int, required=True); ap.add_argument("--days", type=int, default=60)
a = ap.parse_args()
slots = [tuple(map(int, s.split(":"))) for s in a.slots.split(",")]
taken = set()
if a.existing:
    for row in csv.reader(open(a.existing)):
        if row and row[0].strip() and row[0].strip().lower() != "datetime":
            taken.add(dt.datetime.fromisoformat(row[0].strip()).replace(second=0, microsecond=0))
day0 = dt.date.fromisoformat(a.start); out = []
for i in range(a.days):
    day = day0 + dt.timedelta(days=i)
    have = sum(1 for t in taken if t.date() == day)
    for h, m in slots:
        if have >= a.per_day or len(out) >= a.count: break
        t = dt.datetime(day.year, day.month, day.day, h, m)
        if t in taken: continue
        out.append(t); have += 1
    if len(out) >= a.count: break
for t in out: print(t.isoformat(timespec="minutes"), a.tz)
if len(out) < a.count:
    print(f"ONLY {len(out)} of {a.count} could be placed in {a.days} days; report that number, do not pad.", file=sys.stderr); sys.exit(1)
