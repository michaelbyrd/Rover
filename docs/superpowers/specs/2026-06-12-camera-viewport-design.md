# Camera / Viewport Design

**Date:** 2026-06-12

## Context

The current renderer draws the full 20×20 world grid every frame. The rover is bounded to that grid — it stops at the edges. The goal is to make the world large (~200×200) with the rover free to roam it, while the display shows a fixed-size viewport that pans to keep the rover centered. When the rover approaches a world edge, the camera clamps and the rover drifts off-center; cells outside the world boundary render as blank space (not dots).

## Decisions

- **World:** bounded, 200×200. Bounded is structurally simpler and keeps `World#passable?` intact. Migration to infinite later is low-cost: remove the bounds check and change entity placement strategy. The viewport/camera code is identical either way.
- **Viewport size:** 19 columns × 13 rows. Dimensions are Camera constructor defaults, not Environment config — viewport is a display concern, not a world property.
- **Edge behavior:** camera clamps independently on each axis. Viewport window may extend outside world bounds; those cells render blank. The rover drifts off-center when near an edge.
- **Blank cells:** out-of-world cells return `' '` directly in `Renderer#cell_at` — no `Palette.render_blank` method needed (YAGNI).
- **PlayerRover start position:** `(100, 100)` — center of the world so the viewport fills completely on launch.
- **Entity count:** 15 autonomous rovers, 30 obstacles — enough texture to encounter things regularly without cluttering the viewport.
- **`camera.x_range` / `camera.y_range`:** computed fresh on every call (no memoization). Camera holds a live rover reference; arithmetic cost is negligible.
- **Renderer specs:** use a real `Camera` (pure value object, zero side effects) — don't stub it with `instance_double`.

## Architecture

One new class (`Camera`), two modified classes (`Renderer`, `Environment`), one wiring change in `bin/rover`.

### `Camera` (new — `lib/camera.rb`)

Single responsibility: compute the viewport window centered on the rover.

```ruby
Camera.new(rover:, world_size:, viewport_width: 19, viewport_height: 13)

camera.x_range       # Range — may extend below 0 or above world_size-1
camera.y_range       # Range — same
camera.in_world?(x, y)  # true if both coords are within 0..world_size-1
```

`Camera` holds a live reference to the rover so `x_range`/`y_range` always reflect current position at render time. No update needed between ticks.

`in_world?` implementation: `x.between?(0, world_size - 1) && y.between?(0, world_size - 1)`

### `Renderer` (modified — `lib/renderer.rb`)

Gains a `camera:` constructor argument. Replaces full-grid iteration with viewport iteration:

- Iterates `camera.y_range` top-to-bottom × `camera.x_range` left-to-right
- Per cell: `camera.in_world?(x, y)` → false: render blank; true: `world.entity_at(x, y)` → glyph or empty dot
- Border width derived from `viewport_width`, not world size

`world.entity_at` is never called for out-of-world cells.

### `Environment` (modified — `lib/environment.rb`)

Default `@size` changes from `20` to `200`. No structural change.

### `bin/rover` (modified)

```ruby
camera = Camera.new(rover: rover, world_size: environment.size)
renderer = Renderer.new(world: world, camera: camera)
```

`World`, `CLI`, movement logic, and `PlayerRover` are untouched.

## Testing

- `spec/camera_spec.rb` — new file
  - `x_range`/`y_range` centered mid-world
  - Ranges extend negative when rover is near left/bottom edge
  - Ranges extend past world_size when rover is near right/top edge
  - `in_world?` returns true for valid coords, false for out-of-bounds
- `spec/renderer_spec.rb` — extend existing
  - Blank cells (not dots) for out-of-world positions
  - Viewport iterates the correct coordinate range
  - Border width matches viewport_width

## Migration Path to Infinite World

1. Remove `in_bounds?` check from `World#passable?`
2. Change entity placement from grid-seeding at startup to spawn-near-player
3. `Environment#size` becomes viewport size config rather than world size

`Camera` code is unchanged. This is additive work, not a rewrite.
