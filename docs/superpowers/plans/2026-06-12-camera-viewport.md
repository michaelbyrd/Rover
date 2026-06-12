# Camera / Viewport Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the fixed 20×20 full-grid display with a 19×13 viewport that stays centered on the rover as it roams a 200×200 world; cells outside the world boundary render blank.

**Architecture:** A new `Camera` class holds a live rover reference and computes `x_range`/`y_range` fresh on each call. `Renderer` gains a `camera:` dependency and iterates only the camera's viewport window, rendering `' '` for out-of-world cells. `Environment` grows to 200 and `bin/rover` wires everything together.

**Tech Stack:** Ruby, RSpec, colorize gem (disabled in tests via `String.disable_colorization(true)` in `spec_helper.rb`)

---

## File Map

| Action | File | Change |
|--------|------|--------|
| Modify | `lib/player_rover.rb` | Accept `x:`, `y:` kwargs in `initialize` |
| Create | `lib/camera.rb` | New class: viewport window math |
| Create | `spec/camera_spec.rb` | Full test coverage for Camera |
| Modify | `lib/renderer.rb` | Use `camera:` instead of `world.size` |
| Rewrite | `spec/renderer_spec.rb` | Camera-aware specs |
| Modify | `lib/environment.rb` | `DEFAULT_SIZE` 20 → 200 |
| Modify | `bin/rover` | Wire Camera; rover at (100,100); 15 auto rovers, 30 obstacles |

---

## Task 1: Support custom start position in PlayerRover

**Files:**
- Modify: `lib/player_rover.rb`
- Modify: `spec/player_rover_spec.rb`

- [ ] **Step 1: Write the failing test**

Add to `spec/player_rover_spec.rb` after the `'starts at [0, 0]'` example:

```ruby
it 'starts at the given position when x and y are provided' do
  rover = described_class.new(x: 5, y: 7)
  expect(rover.position).to eq([5, 7])
end
```

- [ ] **Step 2: Run test to verify it fails**

```bash
bundle exec rspec spec/player_rover_spec.rb --format documentation
```

Expected: FAIL — `ArgumentError: unknown keyword: x`

- [ ] **Step 3: Update PlayerRover#initialize**

In `lib/player_rover.rb`, change:

```ruby
def initialize
  super
  @direction = :north
end
```

to:

```ruby
def initialize(x: 0, y: 0)
  super(x: x, y: y)
  @direction = :north
end
```

- [ ] **Step 4: Run tests to verify they pass**

```bash
bundle exec rspec spec/player_rover_spec.rb --format documentation
```

Expected: all green

- [ ] **Step 5: Commit**

```bash
git add lib/player_rover.rb spec/player_rover_spec.rb
git commit -m "Support custom start position in PlayerRover"
```

---

## Task 2: Implement Camera

**Files:**
- Create: `spec/camera_spec.rb`
- Create: `lib/camera.rb`

- [ ] **Step 1: Write the failing spec**

Create `spec/camera_spec.rb`:

```ruby
require 'camera'
require 'player_rover'

RSpec.describe Camera do
  let(:rover) { instance_double(PlayerRover, position: [100, 100]) }
  subject(:camera) { described_class.new(rover: rover, world_size: 200) }

  describe '#x_range' do
    it 'is centered on the rover x position' do
      expect(camera.x_range).to eq(91..109)
    end

    it 'extends into negative territory when rover is near the left edge' do
      allow(rover).to receive(:position).and_return([3, 100])
      expect(camera.x_range).to eq(-6..12)
    end

    it 'extends past world_size when rover is near the right edge' do
      allow(rover).to receive(:position).and_return([197, 100])
      expect(camera.x_range).to eq(188..206)
    end
  end

  describe '#y_range' do
    it 'is centered on the rover y position' do
      expect(camera.y_range).to eq(94..106)
    end

    it 'extends into negative territory when rover is near the bottom edge' do
      allow(rover).to receive(:position).and_return([100, 2])
      expect(camera.y_range).to eq(-4..8)
    end

    it 'extends past world_size when rover is near the top edge' do
      allow(rover).to receive(:position).and_return([100, 198])
      expect(camera.y_range).to eq(192..204)
    end
  end

  describe '#in_world?' do
    it 'returns true for a cell within bounds' do
      expect(camera.in_world?(0, 0)).to be true
      expect(camera.in_world?(199, 199)).to be true
    end

    it 'returns false for negative x' do
      expect(camera.in_world?(-1, 0)).to be false
    end

    it 'returns false for negative y' do
      expect(camera.in_world?(0, -1)).to be false
    end

    it 'returns false when x equals world_size' do
      expect(camera.in_world?(200, 0)).to be false
    end

    it 'returns false when y equals world_size' do
      expect(camera.in_world?(0, 200)).to be false
    end
  end
end
```

Range math: `viewport_width=19`, half=`19/2=9`. Rover at x=100: `91..109` (19 cells). Rover at x=3: `-6..12`. Rover at x=197: `188..206`. Same logic applies for y with `viewport_height=13`, half=6.

- [ ] **Step 2: Run spec to verify it fails**

```bash
bundle exec rspec spec/camera_spec.rb
```

Expected: FAIL — `LoadError: cannot load such file -- camera`

- [ ] **Step 3: Implement Camera**

Create `lib/camera.rb`:

```ruby
class Camera
  def initialize(rover:, world_size:, viewport_width: 19, viewport_height: 13)
    @rover = rover
    @world_size = world_size
    @viewport_width = viewport_width
    @viewport_height = viewport_height
  end

  def x_range
    half = viewport_width / 2
    cx = rover.position[0]
    (cx - half)..(cx + half)
  end

  def y_range
    half = viewport_height / 2
    cy = rover.position[1]
    (cy - half)..(cy + half)
  end

  def in_world?(x, y)
    x.between?(0, world_size - 1) && y.between?(0, world_size - 1)
  end

  private

  attr_reader :rover, :world_size, :viewport_width, :viewport_height
end
```

- [ ] **Step 4: Run spec to verify it passes**

```bash
bundle exec rspec spec/camera_spec.rb --format documentation
```

Expected: all green

- [ ] **Step 5: Commit**

```bash
git add lib/camera.rb spec/camera_spec.rb
git commit -m "Implement Camera: viewport window centered on rover"
```

---

## Task 3: Update Renderer to use Camera

`Renderer` replaces the `world.size`-based full-grid iteration with viewport iteration driven by `camera`. Out-of-world cells return `' '` (a single space) to keep column alignment in `join(' ')` — after the `content_rows` test helper strips the border and whitespace, a fully blank row becomes an empty string, distinguishable from a dot-filled row.

**Files:**
- Rewrite: `spec/renderer_spec.rb`
- Modify: `lib/renderer.rb`

- [ ] **Step 1: Rewrite the renderer spec**

Replace the full contents of `spec/renderer_spec.rb` with:

```ruby
require 'player_rover'
require 'camera'
require 'autonomous_rover'
require 'obstacle'
require 'environment'
require 'world'
require 'renderer'

RSpec.describe Renderer do
  let(:rover)       { PlayerRover.new(x: 5, y: 5) }
  let(:environment) { Environment.new(size: 20) }
  let(:world)       { World.new(rover: rover, environment: environment, autonomous_rovers: [], obstacles: []) }
  let(:camera)      { Camera.new(rover: rover, world_size: 20, viewport_width: 3, viewport_height: 3) }
  subject(:renderer) { described_class.new(world: world, camera: camera) }

  def content_rows(output)
    output.lines[1..-2].map { |l| l.strip.delete('║').strip }
  end

  describe '#render' do
    it 'wraps output in a double-line border with a title' do
      lines = renderer.render.lines.map(&:strip)
      expect(lines.first).to start_with('╔')
      expect(lines.last).to start_with('╚')
      expect(lines.first).to include('ROVER CONTROL')
    end

    context 'rover at (5, 5) facing north' do
      it 'renders ▲ at the center of the viewport' do
        rows = content_rows(renderer.render)
        expect(rows[0]).to eq('· · ·')   # y=6
        expect(rows[1]).to eq('· ▲ ·')   # y=5 — rover at center column
        expect(rows[2]).to eq('· · ·')   # y=4
      end
    end

    context 'when rover faces east' do
      it 'shows ▶ at the rover cell' do
        rover.turn_right
        expect(content_rows(renderer.render)[1]).to eq('· ▶ ·')
      end
    end

    context 'when rover faces south' do
      it 'shows ▼ at the rover cell' do
        2.times { rover.turn_right }
        expect(content_rows(renderer.render)[1]).to eq('· ▼ ·')
      end
    end

    context 'when rover faces west' do
      it 'shows ◀ at the rover cell' do
        rover.turn_left
        expect(content_rows(renderer.render)[1]).to eq('· ◀ ·')
      end
    end

    context 'when an autonomous rover is in the viewport' do
      it 'renders ● at its position' do
        world_with_ar = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [AutonomousRover.new(x: 6, y: 5)],
          obstacles:         []
        )
        rows = content_rows(described_class.new(world: world_with_ar, camera: camera).render)
        expect(rows[1]).to eq('· ▲ ●')
      end
    end

    context 'when an obstacle is in the viewport' do
      it 'renders ▪ at its position' do
        world_with_obs = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [],
          obstacles:         [Obstacle.new(x: 5, y: 6)]
        )
        rows = content_rows(described_class.new(world: world_with_obs, camera: camera).render)
        expect(rows[0]).to eq('· ▪ ·')
      end
    end

    context 'when rover is at a world edge' do
      let(:edge_rover)  { PlayerRover.new(x: 0, y: 0) }
      let(:edge_camera) { Camera.new(rover: edge_rover, world_size: 20, viewport_width: 3, viewport_height: 3) }
      let(:edge_world)  { World.new(rover: edge_rover, environment: environment, autonomous_rovers: [], obstacles: []) }

      it 'renders blank (not dots) for the fully out-of-world row' do
        rows = content_rows(described_class.new(world: edge_world, camera: edge_camera).render)
        # x_range=-1..1, y_range=-1..1 — row at y=-1 is entirely out of world
        expect(rows[2]).to eq('')
      end
    end
  end
end
```

- [ ] **Step 2: Run spec to verify it fails**

```bash
bundle exec rspec spec/renderer_spec.rb
```

Expected: FAIL — `ArgumentError: unknown keyword: camera` (or similar)

- [ ] **Step 3: Update Renderer**

Replace the full contents of `lib/renderer.rb` with:

```ruby
require_relative 'palette'

class Renderer
  def initialize(world:, camera:)
    @world = world
    @camera = camera
  end

  def render
    rows = build_rows
    ([border_top] + rows.map { |r| wrap_row(r) } + [border_bottom]).join("\n")
  end

  private

  attr_reader :world, :camera

  def build_rows
    camera.y_range.to_a.reverse.map { |y| build_row(y) }
  end

  def build_row(y)
    camera.x_range.map { |x| cell_at(x, y) }.join(' ')
  end

  def cell_at(x, y)
    return ' ' unless camera.in_world?(x, y)
    entity = world.entity_at(x, y)
    entity ? Palette.render(entity) : Palette.render_empty
  end

  def border_top
    inner = (viewport_width * 2) - 1
    title = '══ ROVER CONTROL '
    padding = '═' * [0, inner - title.length + 1].max
    Palette.colorize_border("╔#{title}#{padding}╗")
  end

  def border_bottom
    Palette.colorize_border("╚#{'═' * ((viewport_width * 2) + 1)}╝")
  end

  def wrap_row(row_str)
    "#{Palette.colorize_border('║')} #{row_str} #{Palette.colorize_border('║')}"
  end

  def viewport_width
    camera.x_range.count
  end
end
```

- [ ] **Step 4: Run spec to verify it passes**

```bash
bundle exec rspec spec/renderer_spec.rb --format documentation
```

Expected: all green

- [ ] **Step 5: Run full suite to check for regressions**

```bash
bundle exec rspec
```

Expected: all green

- [ ] **Step 6: Commit**

```bash
git add lib/renderer.rb spec/renderer_spec.rb
git commit -m "Update Renderer to use Camera viewport"
```

---

## Task 4: Wire up world size, rover start, entity counts, and Camera

**Files:**
- Modify: `lib/environment.rb`
- Modify: `bin/rover`

- [ ] **Step 1: Update DEFAULT_SIZE in Environment**

In `lib/environment.rb`, change:

```ruby
DEFAULT_SIZE = 20
```

to:

```ruby
DEFAULT_SIZE = 200
```

- [ ] **Step 2: Update the environment spec default assertion**

In `spec/environment_spec.rb`, change:

```ruby
it 'defaults to 20' do
  expect(described_class.new.size).to eq(20)
end
```

to:

```ruby
it 'defaults to 200' do
  expect(described_class.new.size).to eq(200)
end
```

- [ ] **Step 3: Run environment spec to confirm it passes**

```bash
bundle exec rspec spec/environment_spec.rb
```

Expected: green

- [ ] **Step 4: Update bin/rover**

Replace the full contents of `bin/rover` with:

```ruby
#!/usr/bin/env ruby

require_relative '../lib/player_rover'
require_relative '../lib/autonomous_rover'
require_relative '../lib/obstacle'
require_relative '../lib/environment'
require_relative '../lib/world'
require_relative '../lib/camera'
require_relative '../lib/renderer'
require_relative '../lib/cli'

rover_count    = 15
obstacle_count = 30

environment = Environment.new
rover       = PlayerRover.new(x: 100, y: 100)

taken = [rover.position]

autonomous_rovers = rover_count.times.map do
  pos = loop do
    candidate = [rand(environment.size), rand(environment.size)]
    break candidate unless taken.include?(candidate)
  end
  taken << pos
  AutonomousRover.new(x: pos[0], y: pos[1])
end

obstacles = obstacle_count.times.map do
  pos = loop do
    candidate = [rand(environment.size), rand(environment.size)]
    break candidate unless taken.include?(candidate)
  end
  taken << pos
  Obstacle.new(x: pos[0], y: pos[1])
end

world    = World.new(rover: rover, environment: environment, autonomous_rovers: autonomous_rovers, obstacles: obstacles)
camera   = Camera.new(rover: rover, world_size: environment.size)
renderer = Renderer.new(world: world, camera: camera)
cli      = CLI.new(world: world, renderer: renderer)

cli.run
```

- [ ] **Step 5: Run the full test suite**

```bash
bundle exec rspec
```

Expected: all green

- [ ] **Step 6: Run rubocop**

```bash
bundle exec rubocop
```

Expected: no offenses. If there are auto-fixable offenses run `bundle exec rubocop -A` then re-check.

- [ ] **Step 7: Smoke test the running app**

```bash
ruby bin/rover
```

Expected: 19×13 viewport centered on (100, 100), rover (▲) at center. Move with WASD — rover stays centered as world scrolls. Walk toward an edge — rover drifts off-center and blank space appears at the boundary. Obstacles (▪) and autonomous rovers (●) visible as you explore.

- [ ] **Step 8: Commit**

```bash
git add lib/environment.rb spec/environment_spec.rb bin/rover
git commit -m "Wire Camera into app: 200x200 world, rover starts at center, 15 autos + 30 obstacles"
```
