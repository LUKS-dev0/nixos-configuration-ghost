---
name: workout-plan
description: 4-day indoor upper/lower workout plan — equipment, constraints, full session tables with rest/times, 8-day rolling cycle, rep logging in ~/notes/workout/, and how to present the plan. Use for any workout, training, rep count, or workout-log task.
---

# Workout plan

Everything about the user's training. Files:

- Plan: `~/notes/workout-plan.md`
- Logs: `~/notes/workout/` — `README.md`, `new-session.sh`, `templates/{upper-a,lower-a,upper-b,lower-b}.md`, `logs/YYYY-MM-DD-<session>.md`
- Start a session: `workout` (next session in the cycle, from the newest log) or `workout upper-a`
  (or `lower-a`, `upper-b`, `lower-b`; `-d YYYY-MM-DD` for another date). `workout` is a
  home-manager wrapper (`home/scripts/workout` in `~/.config/nixos`) around
  `~/notes/workout/new-session.sh`; the script also works standalone: `./new-session.sh upper-a`.

## Hard rules (never violate)

- **Max 3 working sets per exercise — never 4.** (explicit rule.)
- **Never train two days in a row.** Rest day between every session.
- RIR 1–2 on compounds; isolation may go closer to failure.
- **When the user asks for the full plan / plan + times, write out the ENTIRE plan in chat**
  — every exercise, sets × reps, rest, per-exercise time, session totals, cycle total.
  Never summarize it. (asked for explicitly; a condensed reply is unwanted.)
- Schemes are always `N × reps` with N ≤ 3. Rep ranges are targets; progression is done by
  harder variants / tempo / load, not by adding sets.

## Equipment & constraints (indoor winter setup)

- Adjustable bench (flat / incline / decline).
- Sturdy table, used for **dips** (check it doesn't tip, rated for load before elevating feet).
- **One** spinlock dumbbell, **splittable**: plates 4×5 kg + 4×1.5 kg + 4×1.25 kg (31 kg), 1 kg handle.
  **Max 4 plates per end** (8 plates total, symmetric per end). Achievable per-dumbbell loads:
  `1, 3.5, 4, 6, 6.5, 7, 9, 9.5, 11, 12, 13.5, 14, 16, 16.5, 17, 19, 19.5, 21, 23.5, 24, 26, 26.5, 27 kg`
  — max 27 kg (2×5 + 2×1.5 per end + 1 kg handle = 4×5 + 4×1.5 + handle).
  Everything is unilateral (one arm/leg at a time); light isolation uses it split to ~5–8 kg, then
  it's rebuilt for rows / hinges / carries. Load the session in blocks to minimize plate swaps.
- Floor, towel/socks for sliding leg curls, a backpack to load plates into for weighted push-ups/dips.
- **No pull-up bar or rings indoors** — both are outside. Rings/bar only when it's warm enough to
  walk to the outdoor calisthenics gym (fixed bar).
  Rings swing by nature → ring reps are not a benchmark; only strict fixed-bar reps count.
- No planned purchases; doorway pull-up bar / hanging rings inside is the obvious cheap fix and a
  known gap for vertical pull. Post-bar: Upper B becomes pull-ups 3 × 6–8 (stop 1–2 shy of failure)
  + table row 3 sets back-off.

## Cycle (8-day rolling, no weekday tracking)

```
Upper A → rest → Lower A → rest → Upper B → rest → Lower B → rest → repeat
```

Only rule: never two training days in a row. To pick the next session, look at the newest file in
`~/notes/workout/logs/` and take the next one in the cycle.

Why 8 days: the user wants ≥ 1 rest day between every workout, which on a 7-day week caps at 3.5/week;
he chose the strict 8-day rolling cycle over a 7-day fixed schedule (Mon/Wed/Fri/Sun).

## Plan (full, with rest & time)

Rest: per table; default 90 s compounds, 45–60 s isolation. Time estimates include sets + rest;
unilateral estimates cover both sides. Tempo: 2 s down, 1 s pause, controlled up.

### Upper A — push-dominant + heavy row (~35–40 min incl. warm-up, 27 sets, 6 exercises)

Warm-up (5–8 min): arm circles, shoulder dislocations with towel, scapular push-ups, wrist prep,
1–2 easy sets of push-ups + light table rows.

| # | Exercise | Sets × reps | Rest | Time | Notes |
|---|----------|-------------|------|------|-------|
| 1 | Decline push-up (feet on bench) | 3 × 8–12 | 90 s | ~5 min | feet higher → archer push-up → backpack-loaded |
| 2 | One-arm dumbbell row (hand on bench, full 27 kg) | 3 × 8–12 / arm | 60–90 s | ~6 min | 2–3 s eccentric, 1 s squeeze; main back driver |
| 3 | One-arm incline dumbbell press (bench ~30°) | 3 × 8–10 / arm | 60–90 s | ~5 min | ~20–24 kg; alternate arms, hips square |
| 4 | Dips (table edge) | 3 × 10–15 | 90 s | ~5 min | feet floor → elevated → backpack; stop near upper arm parallel to floor, lean slightly forward for chest |
| 5 | Lateral raise (dumbbell split ~6–8 kg) | 3 × 12–15 | 45–60 s | ~4 min | strict, no swing |
| 6 | Hollow hold | 3 × 30–45 s | 45–60 s | ~4 min | curl lower back into floor |

### Lower A — quad-dominant single leg (~30–35 min, 30 sets, 5 + 1 optional)

Warm-up (5–6 min): leg swings, bodyweight squats, split squats, ankle rocks, 1 easy set of Bulgarian split squats.

| # | Exercise | Sets × reps | Rest | Time | Notes |
|---|----------|-------------|------|------|-------|
| 1 | Bulgarian split squat (rear foot on bench, 27 kg in hand) | 3 × 8–10 / leg | 60 s | ~6 min | bodyweight first week if balance shaky, then dumbbell |
| 2 | Bench single-leg squat (pistol progression) | 3 × 5–8 / leg | 60 s | ~5 min | sit-to-stand off bench, touch down; lower seat → front counterweight plate → no seat = pistol |
| 3 | Reverse lunge with dumbbell (27 kg, one hand) | 3 × 10 / leg | 60 s | ~5 min | long step, torso tall |
| 4 | Single-leg calf raise (step/book, dumbbell in hand) | 3 × 12–15 / leg | 45–60 s | ~4 min | 2 s pause in bottom stretch |
| 5 | Side plank | 3 × 30–45 s / side | 30–45 s | ~4 min | — |
| 6 | Goblet squat 27 kg (optional back-off) | 1–2 × 15–20 | 60–90 s | ~3 min | only if legs aren't done |

### Upper B — pull-dominant + vertical push (~35–40 min, 33 sets, 6 exercises)

Warm-up (5–8 min): same as Upper A + easy table rows.

| # | Exercise | Sets × reps | Rest | Time | Notes |
|---|----------|-------------|------|------|-------|
| 1 | One-arm dumbbell overhead press (standing or seated on incline bench) | 3 × 6–10 / arm | 60–90 s | ~5 min | ~16–22 kg; pike push-ups (feet on bench) as alternative |
| 2 | Table inverted row (body straight under table) | 3 × 8–15 | 90 s | ~5 min | overhand upper back, underhand biceps; feet floor → bench |
| 3 | One-arm dumbbell pullover (across bench) | 3 × 10–12 / arm | 60–90 s | ~5 min | 16–20 kg; lats without a bar |
| 4 | Reverse fly / rear-delt raise (dumbbell split ~5–7 kg) | 3 × 12–15 / arm | 45–60 s | ~4 min | 1 s squeeze at top |
| 5 | One-arm dumbbell curl (10–12 kg) | 3 × 10–12 / arm | 45–60 s | ~4 min | 1–2 s eccentric, no swing |
| 6 | Suitcase carry (27 kg, one hand) | 3 × 30–40 s / hand | 60 s | ~5 min | grip + obliques |

### Lower B — hinge + glute (~30–35 min, 25 sets, 5 + 1 optional)

Warm-up (5–6 min): hip circles, glute bridges, leg swings, hamstring sweeps.

| # | Exercise | Sets × reps | Rest | Time | Notes |
|---|----------|-------------|------|------|-------|
| 1 | Single-leg dumbbell Romanian deadlift (27 kg, opposite hand) | 3 × 10–12 / leg | 60–90 s | ~6 min | 3 s eccentric, flat back, push through heel |
| 2 | Bench hip thrust (27 kg across hips) | 3 × 10–15 | 60–90 s | ~5 min | single-leg if two-leg too easy |
| 3 | Sliding leg curl (towel/socks, hips lifted) | 3 × 8–10 | 60 s | ~4 min | slow down = hamstring eccentric |
| 4 | Step-up on bench (dumbbell in hand) | 3 × 10–12 / leg | 60 s | ~5 min | no push-off from back foot |
| 5 | Plate-weighted sit-up or hollow rocks | 3 × 12–15 | 45–60 s | ~4 min | plate 5–10 kg on chest |
| 6 | Single-leg calf raise (optional) | 2 × 12–15 / leg | 45–60 s | ~3 min | if skipped on Lower A |

### Whole plan totals

- Per 8-day cycle: 22 core (+2 optional) exercises · **115 sets** side-counted (max 121 with optional) · **~2 h 05 – 2 h 30**
- Per week average (×7/8): 3.5 sessions · ~100–106 sets · **~1 h 55 – 2 h 10**
- Volume per side per cycle: push 12 (decline push-up 3, dips 3, incline press 3, overhead press 3),
  pull 9 (row 3, table row 3, pullover 3) + curls 3, quads 12 (Bulgarian split squat 3, pistol 3,
  lunge 3, step-up 3), hinge 9 (Romanian deadlift 3, hip thrust 3, sliding curl 3), calves 5, core 9,
  lateral raise 3, reverse fly 3. That's ~8–10 sets/week — lower end of the hypertrophy range on
  purpose (RIR 1–2, 4 sessions per 8 days). If recovery feels easy after 2–3 cycles, add a 7th
  exercise (still 3 sets) rather than a 4th set.

## Logging rep counts

- the user writes reps after each set into `~/notes/workout/logs/`; create the session file with
  `./new-session.sh <session>` if he asks.
- One line per exercise, reps in set order; unilateral `L: … | R: …`; `kg` when the setting differs
  from the plan; `s` for timed holds/carries. Example:
  `- One-arm dumbbell row: L 12, 12, 10 | R 12, 12, 10 @27kg`
- If asked to analyze progress, compare the newest log to earlier ones: look at rep ceilings,
  whether the top of the rep range is hit on all 3 sets (then progress), skipped exercises, or notes
  like "RIR 0".

## Progression order (when a movement gets easy)

1. More reps up to the top of the range
2. Slower eccentric / pause / harder variant (e.g. archer push-up, feet-elevated dips, pistol down a bench height)
3. More load — backpack of plates, heavier dumbbell setting
4. Less rest

## Naming conventions

Use full names everywhere — chat, recount, and the plan file: never BSS, RDL, OHP, DB, rev fly.
Spell out Bulgarian split squat, Romanian deadlift, dumbbell, overhead press, reverse fly.
(the user asked for this explicitly; the plan file already uses the full names throughout.)

## History of the plan

- Built indoor winter version because bar/rings are outside; 8-day rolling cycle chosen over
  7-day fixed; adjustable bench → incline press and decline push-ups included; table → dips and
  inverted rows.
- Sets initially allowed 4 on a few exercises; the user capped everything at 3.
- Pull-up baseline recorded on the fixed bar; rings swing → not a benchmark.
- Timings added twice: per-exercise and session/cycle totals; an earlier chat claim of "55–70 min
  per session" was wrong (real: ~30–40 min).
