# Rover — New Features Design Spec
_2026-06-05_

## Overview

Three new features added to the existing rover CLI:

1. **Boundary locking** — the player rover cannot leave the grid; moves into walls are silently ignored
2. **Autonomous rovers** — configurable number of `o`-glyph rovers that each take one random step after every player keypress, moving in fixed initialization order
3. **Obstacles** — configurable number of static `#`-glyph cells placed randomly at startup

All objects are solid: no two entities may occupy the same cell. Blocked moves (rover into wall, rover into entity, autonomous rover into wall or entity) are silently ignored.

Grid default size increases from 10 to 20.

---

## Architecture

The core change is a new `World` class that mediates all movement and acts as the constraint provider for entity movement decisions.

### Dependency graph

```
CLI → World → Rover
CLI → World → AutonomousRover (0..n)
CLI → World → Obstacle (0..n)
CLI → World → Environment
CLI → Renderer → World
```

### File map

| File | Action | Responsibility |
|------|--------|----------------|
| `lib/navigation.rb` | Create | Shared DIRECTIONS and DELTAS constants |
| `lib/world.rb` | Create | Movement mediation, collision detection, autonomous rover ticks |
| `lib/autonomous_rover.rb` | Create | Position tracking, random movement |
| `lib/obstacle.rb` | Create | Static position value object |
| `lib/null_constraint.rb` | Create | Always-passable constraint for defaults and testing |
| `lib/rover.rb` | Modify | Accept constraint in move methods; add `glyph`; include Navigation |
| `lib/environment.rb` | Modify | Default size 10 → 20 |
| `lib/renderer.rb` | Modify | Take `world:` instead of `rover:` + `environment:`; remove off-grid logic |
| `lib/cli.rb` | Modify | Dispatch to World; call `world.tick` after every keypress |
| `bin/rover` | Modify | Wire new objects; handle random initial placement |

---

## Classes

### `Navigation` (module)

Shared constants included by any class that needs directional movement.

```ruby
DIRECTIONS = %i[north east south west].freeze
DELTAS = {
  north: [ 0,  1],
  east:  [ 1,  0],
  south: [ 0, -1],
  west:  [-1,  0]
}.freeze
```

---

### `NullConstraint`

Always returns true from `passable?`. Used as the default constraint in `Rover#move_forward` / `move_backward` so those methods work without a world reference (tests, initial setup).

---

### `World`

Mediates all player movement and autonomous rover ticks. Implements the constraint interface (`passable?`) so entities can call it without knowing it is `World`.

**Constructor args:** `rover:`, `environment:`, `autonomous_rovers:`, `obstacles:`

**Public messages:**

- `move_player_forward` — calls `rover.move_forward(self)`
- `move_player_backward` — calls `rover.move_backward(self)`
- `turn_player_left` — calls `rover.turn_left` (turning has no spatial constraint)
- `turn_player_right` — calls `rover.turn_right`
- `tick` — calls `autonomous_rover.attempt_random_move(self)` on each autonomous rover in fixed initialization order
- `passable?(x, y)` — returns true if `[x, y]` is in bounds and not occupied by any entity
- `entity_at(x, y)` — returns the entity whose position is `[x, y]`, or nil
- `rover` — exposes the player rover (for status line in CLI)
- `environment` — exposes the environment (for Renderer grid size)

**Private:**

- `in_bounds?(x, y)` — checks `x` and `y` against `environment.size`
- `occupied?(x, y)` — checks whether any entity in `all_entities` occupies `[x, y]`
- `all_entities` — returns `[rover] + autonomous_rovers + obstacles`

`passable?` queries entity positions dynamically — this is World fulfilling its own responsibility (answering "can something go here?"), not reaching into another object's decision-making.

---

### `Rover` (modified)

Movement methods now accept an optional constraint. Internally, a private `project(factor)` method computes the candidate position without mutating state. The move only commits if the constraint approves.

```ruby
def move_forward(constraint = NullConstraint.new)
  nx, ny = project(+1)
  move_by(+1) if constraint.passable?(nx, ny)
end

def move_backward(constraint = NullConstraint.new)
  nx, ny = project(-1)
  move_by(-1) if constraint.passable?(nx, ny)
end
```

`Rover` also gains a `glyph` method returning `GLYPHS[direction]`, removing that display knowledge from `Renderer`.

`Rover` includes `Navigation` for `DIRECTIONS` and `DELTAS`.

---

### `AutonomousRover`

Tracks position only (no direction). Includes `Navigation`.

**Constructor args:** `x:`, `y:`

**Public messages:**

- `attempt_random_move(constraint)` — picks one random direction, computes the candidate position, moves if the constraint approves; stays put if blocked
- `position` — returns `[x, y]`
- `glyph` — returns `'o'`

**Private:** `move_to(x, y)`

---

### `Obstacle`

Static value object. Never moves.

**Constructor args:** `x:`, `y:`

**Public messages:**

- `position` — returns `[x, y]`
- `glyph` — returns `'#'`

---

### `Renderer` (modified)

Constructor changes to `world:`. Grid size sourced from `world.environment.size`. Cell rendering delegates to `world.entity_at`:

```ruby
def cell_at(x, y)
  entity = world.entity_at(x, y)
  entity ? entity.glyph : '·'
end
```

Off-grid notice removed — boundary locking makes it unreachable.

---

### `CLI` (modified)

Constructor changes to `world:, renderer:`. Dispatch table maps to World messages:

```ruby
COMMANDS = {
  'w' => :move_player_forward,
  's' => :move_player_backward,
  'a' => :turn_player_left,
  'd' => :turn_player_right
}.freeze
```

After every non-quit keypress (including unrecognized keys), CLI calls `world.tick`. The status line comes from `world.rover.status`.

---

### `bin/rover` (modified)

Default counts:

```ruby
ROVER_COUNT    = 2
OBSTACLE_COUNT = 1
```

Initialization generates non-overlapping random positions for autonomous rovers and obstacles (the player rover always starts at `[0, 0]`). Constructs `World`, `Renderer`, and `CLI` via dependency injection.

---

## Testing

**`Navigation`** — no tests; pure constants.

**`NullConstraint`** — trivial; `passable?` always returns true.

**`Rover`** — existing tests stay. New cases:
- `move_forward` / `move_backward` with a blocking constraint (rover stays put)
- `move_forward` / `move_backward` with a passing constraint (rover moves)
- `glyph` returns correct character per direction

**`AutonomousRover`**
- `attempt_random_move` with a passing constraint moves the rover
- `attempt_random_move` with a blocking constraint leaves position unchanged
- `position` and `glyph` basics

**`Obstacle`** — `position` and `glyph`.

**`World`**
- `passable?` returns true for in-bounds empty cell, false for out-of-bounds, false for occupied cell
- `move_player_forward` passes world as constraint to rover
- `tick` calls `attempt_random_move` on each autonomous rover in order
- `entity_at` returns correct entity or nil
- Uses doubles for all collaborators

**`Renderer`** — existing structure stays. Inject a world double responding to `entity_at` and `environment`. Test that nil entity renders `·` and an entity with a glyph renders that glyph.

**`CLI`** — existing dispatch tests stay. Add: `world.tick` is called after each keypress.
