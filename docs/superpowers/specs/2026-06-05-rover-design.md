# Rover CLI — Design Spec
_2026-06-05_

## Overview

A command line app that renders a grid and moves a rover around a 2D plane using WASD controls. The rover tracks position and direction; the app re-renders the grid after each command.

---

## Architecture

Four classes across three lib files, plus one executable. Dependencies are strictly one-directional — no circular references.

```
bin/rover        # entry point: instantiates objects, calls cli.run
lib/rover.rb     # position, direction, movement logic
lib/environment.rb  # world configuration (size)
lib/renderer.rb  # renders the grid viewport as a string
lib/cli.rb       # input loop, wires all objects together
```

Dependency graph:

```
CLI → Renderer → Rover
CLI → Renderer → Environment
CLI → Rover
```

`Rover` and `Environment` have no dependencies. `Renderer` depends on both. `CLI` depends on `Rover` and `Renderer` only — it never directly touches `Environment`.

---

## Classes

### `Rover`

Holds position and direction. Exposes movement messages. No knowledge of the grid or display.

**State:** `x`, `y` (integers), `direction` (symbol)

**Initial state:** `x=0`, `y=0`, `direction=:north`

**Public messages:**
- `move_forward` — advance one step in current direction
- `move_backward` — retreat one step (opposite of current direction)
- `turn_left` — rotate 90° counter-clockwise
- `turn_right` — rotate 90° clockwise
- `position` — returns `[x, y]`
- `direction` — returns current facing symbol

**Movement deltas:**
| Direction | x | y  |
|-----------|---|----|
| `:north`  | 0 | +1 |
| `:south`  | 0 | -1 |
| `:east`   | +1| 0  |
| `:west`   | -1| 0  |

**Direction cycling:** stored as `[:north, :east, :south, :west]`. `turn_right` advances the index (mod 4); `turn_left` retreats it. No conditionals.

---

### `Environment`

Represents the world the rover moves in. Holds configuration; no rendering logic.

**State:** `size` (integer, default: 10)

**Public messages:**
- `size` — returns the grid dimension

Exists as a separate class so future properties (obstacles, terrain, bounds behavior) can be added without touching rendering.

---

### `Renderer`

Produces the grid as a string. Pure output — no mutation. Receives `rover:` and `environment:` as constructor arguments.

**Public messages:**
- `render` — returns the full grid string

**Rendering rules:**
- Grid is `size × size` cells
- Empty cells: `·`
- Rover cell (when in bounds): direction glyph — `^` `>` `v` `<` (north, east, south, west)
- Axes: x increases right (columns), y increases up (rows 0 rendered at bottom)
- Rover off-grid: all `·` cells; appends a line `[rover off-grid at (x, y)]`

All coordinate math is private.

---

### `CLI`

Orchestrator and input loop. Owns no domain logic.

**Constructor args:** `rover:`, `renderer:`

**Public messages:**
- `run` — starts the input loop

**Loop sequence:**
1. Clear terminal
2. Print `renderer.render`
3. Print status line: `Position: (x, y) | Facing: north` (uses rover.position and rover.direction)
4. Read single keypress (no Enter required)
5. Dispatch:
   - `w` → `rover.move_forward`
   - `s` → `rover.move_backward`
   - `a` → `rover.turn_left`
   - `d` → `rover.turn_right`
   - `q` → exit
   - unknown → silently ignored

All dispatch logic is in private methods.

---

### `bin/rover` (entry point)

```ruby
#!/usr/bin/env ruby
require_relative '../lib/rover'
require_relative '../lib/environment'
require_relative '../lib/renderer'
require_relative '../lib/cli'

rover       = Rover.new
environment = Environment.new
renderer    = Renderer.new(rover: rover, environment: environment)
cli         = CLI.new(rover: rover, renderer: renderer)

cli.run
```

---

## POODR Principles Applied

- **SRP:** every class and method has one reason to change
- **Hide instance variables:** all ivars wrapped with `attr_reader`; no bare `@var` access outside accessors
- **Dependency injection:** all collaborators passed as constructor arguments
- **Tell, don't ask:** `Renderer` asks `Rover` for position/direction via messages; it does not read state and act on it externally
- **Small, intention-revealing methods:** each method does one thing and is named for what it accomplishes

---

## Testing

Each class is tested in isolation via RSpec.

- `Rover` — unit tests for all movement and turn combinations, position/direction queries
- `Environment` — trivial; test default size and custom size
- `Renderer` — test rendered output for rover in-bounds (each direction glyph, correct cell), rover at boundary, rover off-grid
- `CLI` — test dispatch table maps each key to the correct rover message; test unknown keys are ignored (no integration test of the full loop needed)
