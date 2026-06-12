# Autonomous Rover Tick Cycle

**Date:** 2026-06-12

## Problem

Autonomous rovers currently move only when the player presses a key — `world.tick` is called after every keypress in `CLI#run`. Standing still means the world is frozen. The intended behavior is autonomous rovers moving on their own schedule, independent of player input.

## Solution

Wall-clock timer using `IO.select` with a timeout. Single-threaded, no mutex required.

## Approach

Replace the blocking `input.getch` call in `CLI#run` with `IO.select([input], nil, nil, timeout)`. Track `last_tick` (a `Time`) each loop iteration. The timeout is the remaining time until the next 500ms interval.

- Input arrives → process the key (player move only, no tick)
- Timeout → `world.tick`, reset `last_tick`
- Display re-renders at the top of each loop iteration either way

Rapid keypresses do not reset the timer — `last_tick` is wall-time-based so ticks fire every 500ms regardless of input rate.

## Data Flow

```
display
↓
timeout = max(0, TICK_INTERVAL - elapsed_since_last_tick)
↓
IO.select([input], nil, nil, timeout)
↓
returned input?  → input.getch → dispatch key
returned nil?    → world.tick; last_tick = Time.now
↓
repeat
```

## Constants

- `TICK_INTERVAL = 0.5` (seconds)

## Testability

`IO.select` does not work with `StringIO` (used in existing CLI specs). Extract a private `wait_for_input(timeout)` method that wraps `IO.select`. Tests stub this method to return either truthy (simulate keypress ready) or `nil` (simulate timeout). No other test files change.

## Files Changed

- `lib/cli.rb` — only file modified

## What Does Not Change

`World`, `Renderer`, `Camera`, `PlayerRover`, `AutonomousRover`, `Obstacle`, `Palette`, `Environment` — untouched.

## Verification

Run `ruby bin/rover`, stand still: autonomous rovers move visibly every ~500ms. Press keys: player moves immediately, rovers continue on their independent timer.
