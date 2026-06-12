# Display Polish Design

**Date:** 2026-06-12
**Status:** Approved

## Context

The rover display uses plain ASCII glyphs (`^ > v < o # ·`) and `system('clear')` for screen refresh. The goal is to upgrade to a polished terminal UI: richer Unicode glyphs, the Slate color palette, a double-line box border around the grid, and flicker-free in-place redraws. Two lightweight gems are added: `colorize` (zero-dependency ANSI colors) and `tty-cursor` (single TTY component for cursor movement).

## Glyphs

Each entity class gets updated Unicode characters and a new `color` method returning a symbol used by `Palette`.

| Entity | Old | New | Color key |
|---|---|---|---|
| `PlayerRover` north/east/south/west | `^ > v <` | `▲ ▶ ▼ ◀` | `:player` |
| `AutonomousRover` | `o` | `●` | `:auto` |
| `Obstacle` | `#` | `▪` | `:obstacle` |
| Empty cell | `·` | `·` | `:empty` |

## Palette

New `lib/palette.rb` centralizes all color logic. Maps color keys to `colorize` ANSI calls using the Slate theme:

- `:player` — `light_green` bold
- `:auto` — `light_blue`
- `:obstacle` — `light_red`
- `:empty` — dark gray (`:dark`)
- `:border` — gray

Exposes two methods consumed by `Renderer`:
- `Palette.render(entity)` — applies `entity.color` to `entity.glyph`
- `Palette.render_empty` — returns the dimmed `·`

Color logic lives in one place. Entities declare intent (`:player`, `:auto`, `:obstacle`); `Palette` handles presentation.

## Renderer

`Renderer#render` wraps the grid in a double-line Unicode box with a header line:

```
╔══ ROVER CONTROL ══════════════════════╗
║ · · ● · · · · · · · · · · · · · · · · ║
║ ...20 rows...                          ║
╚════════════════════════════════════════╝
```

Border width is computed from `world.size` at render time. `cell_at` delegates to `Palette.render(entity)` or `Palette.render_empty` instead of calling `entity.glyph` directly.

New private methods in `Renderer`: `border_top`, `border_bottom`, `wrap_row(row_str)`.

## Status Line

The status line text is unchanged — it continues to use `world.status` (currently `"Position: (0, 0) | Facing: north"`). Styling or reformatting the status line is out of scope for this design.

## CLI — Flicker-Free Redraw

Replace `system('clear')` with `tty-cursor` in-place overwrite:

```ruby
def display
  output = [renderer.render, status_line].join("\n")
  print TTY::Cursor.up(@lines_printed) if @lines_printed
  puts output
  @lines_printed = output.lines.count + 1
end
```

Grid size is fixed (20×20), so line count is stable across redraws. First call prints normally; subsequent calls move the cursor up and overwrite.

## Files Changed

- `Gemfile` — add `colorize`, `tty-cursor`
- `lib/player_rover.rb` — update `GLYPHS` hash, add `color` method
- `lib/autonomous_rover.rb` — update `glyph`, add `color` method
- `lib/obstacle.rb` — update `glyph`, add `color` method
- `lib/palette.rb` — new file
- `lib/renderer.rb` — call `Palette`, add border methods
- `lib/cli.rb` — flicker-free redraw
- `spec/spec_helper.rb` — `String.disable_colorization(true)`
- `spec/palette_spec.rb` — new file
- `spec/player_rover_spec.rb`, `spec/autonomous_rover_spec.rb`, `spec/obstacle_spec.rb`, `spec/renderer_spec.rb` — update expected glyph strings

## Verification

1. `bundle install` — confirms both gems resolve cleanly
2. `bundle exec rspec` — all specs pass with no ANSI noise in assertions
3. `bundle exec rubocop` — zero offenses
4. `bin/rover` — grid renders with box border and slate colors; autonomous rovers animate without screen flicker
