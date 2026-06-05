# New Features Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add boundary locking, autonomous rovers, and static obstacles to the rover CLI, mediated by a new `World` class that acts as the constraint provider for all entity movement.

**Architecture:** A new `World` class owns collision detection and implements `passable?(x, y)`. Rover and AutonomousRover accept a constraint at move time and call `constraint.passable?` internally — they never expose position candidates externally. CLI dispatches to World instead of Rover directly, and calls `world.tick` after every non-quit keypress to advance autonomous rovers.

**Tech Stack:** Ruby, RSpec, io/console (stdlib)

---

## File Map

| File | Action | Responsibility |
|------|--------|----------------|
| `lib/navigation.rb` | Create | Shared `DIRECTIONS` and `DELTAS` constants |
| `lib/null_constraint.rb` | Create | Always-passable constraint (default for move methods and tests) |
| `lib/autonomous_rover.rb` | Create | Position + random movement |
| `lib/obstacle.rb` | Create | Static position value object |
| `lib/world.rb` | Create | Movement mediation, collision detection, tick |
| `lib/rover.rb` | Modify | Include Navigation; accept constraint in move methods; add `glyph` |
| `lib/environment.rb` | Modify | Default size 10 → 20 |
| `lib/renderer.rb` | Modify | Take `world:` instead of `rover:` + `environment:`; remove off-grid logic |
| `lib/cli.rb` | Modify | Dispatch to World; call `world.tick` after every non-quit keypress |
| `bin/rover` | Modify | Wire all objects; random initial placement |
| `spec/null_constraint_spec.rb` | Create | NullConstraint tests |
| `spec/autonomous_rover_spec.rb` | Create | AutonomousRover tests |
| `spec/obstacle_spec.rb` | Create | Obstacle tests |
| `spec/world_spec.rb` | Create | World tests |
| `spec/rover_spec.rb` | Modify | Add constraint and glyph tests |
| `spec/environment_spec.rb` | Modify | Update default size expectation |
| `spec/renderer_spec.rb` | Modify | Replace to use World |
| `spec/cli_spec.rb` | Modify | Replace to dispatch to World; add tick test |

---

## Task 1: Foundation — Navigation, NullConstraint, Environment

**Files:**
- Create: `lib/navigation.rb`
- Create: `lib/null_constraint.rb`
- Create: `spec/null_constraint_spec.rb`
- Modify: `lib/environment.rb`
- Modify: `spec/environment_spec.rb`

- [ ] **Step 1: Create `lib/navigation.rb`**

```ruby
module Navigation
  DIRECTIONS = %i[north east south west].freeze
  DELTAS = {
    north: [ 0,  1],
    east:  [ 1,  0],
    south: [ 0, -1],
    west:  [-1,  0]
  }.freeze
end
```

- [ ] **Step 2: Write the failing NullConstraint spec**

Create `spec/null_constraint_spec.rb`:

```ruby
require 'null_constraint'

RSpec.describe NullConstraint do
  subject(:constraint) { described_class.new }

  describe '#passable?' do
    it 'always returns true regardless of coordinates' do
      expect(constraint.passable?(0, 0)).to be true
      expect(constraint.passable?(-1, 999)).to be true
    end
  end
end
```

- [ ] **Step 3: Run the spec and verify it fails**

```bash
bundle exec rspec spec/null_constraint_spec.rb
```

Expected: `LoadError: cannot load such file -- null_constraint`

- [ ] **Step 4: Create `lib/null_constraint.rb`**

```ruby
class NullConstraint
  def passable?(_x, _y)
    true
  end
end
```

- [ ] **Step 5: Run the spec and verify it passes**

```bash
bundle exec rspec spec/null_constraint_spec.rb
```

Expected: 1 example, 0 failures

- [ ] **Step 6: Update Environment default size**

In `lib/environment.rb`, change `DEFAULT_SIZE = 10` to `DEFAULT_SIZE = 20`:

```ruby
class Environment
  DEFAULT_SIZE = 20

  attr_reader :size

  def initialize(size: DEFAULT_SIZE)
    @size = size
  end
end
```

- [ ] **Step 7: Update the environment spec to expect 20**

In `spec/environment_spec.rb`, change the default size expectation:

```ruby
require 'environment'

RSpec.describe Environment do
  describe '#size' do
    it 'defaults to 20' do
      expect(described_class.new.size).to eq(20)
    end

    it 'accepts a custom size' do
      expect(described_class.new(size: 5).size).to eq(5)
    end
  end
end
```

- [ ] **Step 8: Run the full suite and verify it passes**

```bash
bundle exec rspec
```

Expected: all examples pass

- [ ] **Step 9: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec
git add lib/navigation.rb lib/null_constraint.rb spec/null_constraint_spec.rb lib/environment.rb spec/environment_spec.rb
git commit -m "Add Navigation module, NullConstraint, and increase default grid to 20x20"
```

---

## Task 2: Rover — constraint support and glyph

**Files:**
- Modify: `lib/rover.rb`
- Modify: `spec/rover_spec.rb`

- [ ] **Step 1: Write the failing tests**

Add these blocks to `spec/rover_spec.rb` (inside `RSpec.describe Rover do`, after existing tests):

```ruby
describe '#move_forward' do
  context 'with a blocking constraint' do
    it 'does not move' do
      constraint = double('constraint', passable?: false)
      rover.move_forward(constraint)
      expect(rover.position).to eq([0, 0])
    end
  end
end

describe '#move_backward' do
  context 'with a blocking constraint' do
    it 'does not move' do
      constraint = double('constraint', passable?: false)
      rover.move_backward(constraint)
      expect(rover.position).to eq([0, 0])
    end
  end
end

describe '#glyph' do
  it 'returns ^ when facing north' do
    expect(rover.glyph).to eq('^')
  end

  it 'returns > when facing east' do
    rover.turn_right
    expect(rover.glyph).to eq('>')
  end

  it 'returns v when facing south' do
    2.times { rover.turn_right }
    expect(rover.glyph).to eq('v')
  end

  it 'returns < when facing west' do
    rover.turn_left
    expect(rover.glyph).to eq('<')
  end
end
```

- [ ] **Step 2: Run the new tests and verify they fail**

```bash
bundle exec rspec spec/rover_spec.rb
```

Expected: the 6 new examples fail (`NoMethodError` for `glyph`, constraint tests fail because `move_forward` doesn't accept args)

- [ ] **Step 3: Replace `lib/rover.rb`**

```ruby
require 'navigation'
require 'null_constraint'

class Rover
  include Navigation

  GLYPHS = {
    north: '^',
    east:  '>',
    south: 'v',
    west:  '<'
  }.freeze

  attr_reader :direction

  def initialize
    @x = 0
    @y = 0
    @direction = :north
  end

  def position
    [x, y]
  end

  def move_forward(constraint = NullConstraint.new)
    nx, ny = project(+1)
    move_by(+1) if constraint.passable?(nx, ny)
  end

  def move_backward(constraint = NullConstraint.new)
    nx, ny = project(-1)
    move_by(-1) if constraint.passable?(nx, ny)
  end

  def turn_right
    @direction = rotate_by(+1)
  end

  def turn_left
    @direction = rotate_by(-1)
  end

  def glyph
    GLYPHS[direction]
  end

  def status
    x, y = position
    "Position: (#{x}, #{y}) | Facing: #{direction}"
  end

  private

  attr_reader :x, :y

  def rotate_by(steps)
    DIRECTIONS[(DIRECTIONS.index(direction) + steps) % DIRECTIONS.size]
  end

  def project(factor)
    dx, dy = DELTAS[direction]
    [x + (dx * factor), y + (dy * factor)]
  end

  def move_by(factor)
    @x, @y = project(factor)
  end
end
```

- [ ] **Step 4: Run the full rover spec and verify it passes**

```bash
bundle exec rspec spec/rover_spec.rb
```

Expected: all examples pass (existing tests still work because NullConstraint is the default)

- [ ] **Step 5: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec spec/rover_spec.rb
git add lib/rover.rb spec/rover_spec.rb
git commit -m "Add constraint support and glyph to Rover; extract movement constants to Navigation"
```

---

## Task 3: AutonomousRover

**Files:**
- Create: `lib/autonomous_rover.rb`
- Create: `spec/autonomous_rover_spec.rb`

- [ ] **Step 1: Write the failing spec**

Create `spec/autonomous_rover_spec.rb`:

```ruby
require 'autonomous_rover'

RSpec.describe AutonomousRover do
  subject(:rover) { described_class.new(x: 5, y: 5) }

  describe '#position' do
    it 'returns the initial position' do
      expect(rover.position).to eq([5, 5])
    end
  end

  describe '#glyph' do
    it 'returns o' do
      expect(rover.glyph).to eq('o')
    end
  end

  describe '#attempt_random_move' do
    context 'when the constraint allows the move' do
      it 'changes position to an adjacent cell' do
        constraint = double('constraint', passable?: true)
        rover.attempt_random_move(constraint)
        expect(rover.position).not_to eq([5, 5])
      end
    end

    context 'when the constraint blocks the move' do
      it 'does not change position' do
        constraint = double('constraint', passable?: false)
        rover.attempt_random_move(constraint)
        expect(rover.position).to eq([5, 5])
      end
    end
  end
end
```

- [ ] **Step 2: Run the spec and verify it fails**

```bash
bundle exec rspec spec/autonomous_rover_spec.rb
```

Expected: `LoadError: cannot load such file -- autonomous_rover`

- [ ] **Step 3: Create `lib/autonomous_rover.rb`**

```ruby
require 'navigation'

class AutonomousRover
  include Navigation

  def initialize(x:, y:)
    @x = x
    @y = y
  end

  def attempt_random_move(constraint)
    direction = DIRECTIONS.sample
    dx, dy = DELTAS[direction]
    nx, ny = x + dx, y + dy
    move_to(nx, ny) if constraint.passable?(nx, ny)
  end

  def position
    [x, y]
  end

  def glyph
    'o'
  end

  private

  attr_reader :x, :y

  def move_to(nx, ny)
    @x = nx
    @y = ny
  end
end
```

- [ ] **Step 4: Run the spec and verify it passes**

```bash
bundle exec rspec spec/autonomous_rover_spec.rb
```

Expected: 4 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec spec/autonomous_rover_spec.rb
git add lib/autonomous_rover.rb spec/autonomous_rover_spec.rb
git commit -m "Add AutonomousRover with random movement and constraint support"
```

---

## Task 4: Obstacle

**Files:**
- Create: `lib/obstacle.rb`
- Create: `spec/obstacle_spec.rb`

- [ ] **Step 1: Write the failing spec**

Create `spec/obstacle_spec.rb`:

```ruby
require 'obstacle'

RSpec.describe Obstacle do
  subject(:obstacle) { described_class.new(x: 3, y: 7) }

  describe '#position' do
    it 'returns [x, y]' do
      expect(obstacle.position).to eq([3, 7])
    end
  end

  describe '#glyph' do
    it 'returns #' do
      expect(obstacle.glyph).to eq('#')
    end
  end
end
```

- [ ] **Step 2: Run the spec and verify it fails**

```bash
bundle exec rspec spec/obstacle_spec.rb
```

Expected: `LoadError: cannot load such file -- obstacle`

- [ ] **Step 3: Create `lib/obstacle.rb`**

```ruby
class Obstacle
  def initialize(x:, y:)
    @x = x
    @y = y
  end

  def position
    [x, y]
  end

  def glyph
    '#'
  end

  private

  attr_reader :x, :y
end
```

- [ ] **Step 4: Run the spec and verify it passes**

```bash
bundle exec rspec spec/obstacle_spec.rb
```

Expected: 2 examples, 0 failures

- [ ] **Step 5: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec spec/obstacle_spec.rb
git add lib/obstacle.rb spec/obstacle_spec.rb
git commit -m "Add Obstacle value object"
```

---

## Task 5: World

**Files:**
- Create: `lib/world.rb`
- Create: `spec/world_spec.rb`

- [ ] **Step 1: Write the failing spec**

Create `spec/world_spec.rb`:

```ruby
require 'rover'
require 'autonomous_rover'
require 'obstacle'
require 'environment'
require 'world'

RSpec.describe World do
  let(:rover)       { instance_double(Rover,          position: [0, 0]) }
  let(:environment) { instance_double(Environment,    size: 10) }
  let(:auto_rover)  { instance_double(AutonomousRover, position: [5, 5]) }
  let(:obstacle)    { instance_double(Obstacle,        position: [3, 3]) }

  subject(:world) do
    described_class.new(
      rover:             rover,
      environment:       environment,
      autonomous_rovers: [auto_rover],
      obstacles:         [obstacle]
    )
  end

  describe '#passable?' do
    it 'returns true for an empty in-bounds cell' do
      expect(world.passable?(1, 1)).to be true
    end

    it 'returns false when x is negative' do
      expect(world.passable?(-1, 0)).to be false
    end

    it 'returns false when x equals grid size' do
      expect(world.passable?(10, 0)).to be false
    end

    it 'returns false when y is negative' do
      expect(world.passable?(0, -1)).to be false
    end

    it 'returns false when y equals grid size' do
      expect(world.passable?(0, 10)).to be false
    end

    it 'returns false when the rover occupies the cell' do
      expect(world.passable?(0, 0)).to be false
    end

    it 'returns false when an autonomous rover occupies the cell' do
      expect(world.passable?(5, 5)).to be false
    end

    it 'returns false when an obstacle occupies the cell' do
      expect(world.passable?(3, 3)).to be false
    end
  end

  describe '#entity_at' do
    it 'returns the rover when queried at the rover position' do
      expect(world.entity_at(0, 0)).to eq(rover)
    end

    it 'returns an autonomous rover when queried at its position' do
      expect(world.entity_at(5, 5)).to eq(auto_rover)
    end

    it 'returns an obstacle when queried at its position' do
      expect(world.entity_at(3, 3)).to eq(obstacle)
    end

    it 'returns nil for an empty cell' do
      expect(world.entity_at(1, 1)).to be_nil
    end
  end

  describe '#move_player_forward' do
    it 'passes world as the constraint to rover' do
      expect(rover).to receive(:move_forward).with(world)
      world.move_player_forward
    end
  end

  describe '#move_player_backward' do
    it 'passes world as the constraint to rover' do
      expect(rover).to receive(:move_backward).with(world)
      world.move_player_backward
    end
  end

  describe '#turn_player_left' do
    it 'tells the rover to turn left' do
      expect(rover).to receive(:turn_left)
      world.turn_player_left
    end
  end

  describe '#turn_player_right' do
    it 'tells the rover to turn right' do
      expect(rover).to receive(:turn_right)
      world.turn_player_right
    end
  end

  describe '#tick' do
    it 'tells each autonomous rover to attempt a random move with world as constraint' do
      expect(auto_rover).to receive(:attempt_random_move).with(world)
      world.tick
    end

    it 'moves autonomous rovers in initialization order' do
      auto_rover2 = instance_double(AutonomousRover, position: [7, 7])
      ordered_world = described_class.new(
        rover:             rover,
        environment:       environment,
        autonomous_rovers: [auto_rover, auto_rover2],
        obstacles:         []
      )
      order = []
      allow(auto_rover).to  receive(:attempt_random_move) { order << :first }
      allow(auto_rover2).to receive(:attempt_random_move) { order << :second }
      ordered_world.tick
      expect(order).to eq(%i[first second])
    end
  end
end
```

- [ ] **Step 2: Run the spec and verify it fails**

```bash
bundle exec rspec spec/world_spec.rb
```

Expected: `LoadError: cannot load such file -- world`

- [ ] **Step 3: Create `lib/world.rb`**

```ruby
class World
  attr_reader :rover, :environment

  def initialize(rover:, environment:, autonomous_rovers:, obstacles:)
    @rover             = rover
    @environment       = environment
    @autonomous_rovers = autonomous_rovers
    @obstacles         = obstacles
  end

  def move_player_forward
    rover.move_forward(self)
  end

  def move_player_backward
    rover.move_backward(self)
  end

  def turn_player_left
    rover.turn_left
  end

  def turn_player_right
    rover.turn_right
  end

  def tick
    autonomous_rovers.each { |ar| ar.attempt_random_move(self) }
  end

  def passable?(x, y)
    in_bounds?(x, y) && !occupied?(x, y)
  end

  def entity_at(x, y)
    all_entities.find { |e| e.position == [x, y] }
  end

  private

  attr_reader :autonomous_rovers, :obstacles

  def in_bounds?(x, y)
    x >= 0 && x < environment.size && y >= 0 && y < environment.size
  end

  def occupied?(x, y)
    all_entities.any? { |e| e.position == [x, y] }
  end

  def all_entities
    [rover] + autonomous_rovers + obstacles
  end
end
```

- [ ] **Step 4: Run the spec and verify it passes**

```bash
bundle exec rspec spec/world_spec.rb
```

Expected: all examples pass

- [ ] **Step 5: Run the full suite to check for regressions**

```bash
bundle exec rspec
```

Expected: all examples pass

- [ ] **Step 6: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec
git add lib/world.rb spec/world_spec.rb
git commit -m "Add World class with collision detection and autonomous rover tick"
```

---

## Task 6: Renderer

**Files:**
- Modify: `lib/renderer.rb`
- Modify: `spec/renderer_spec.rb`

- [ ] **Step 1: Replace `spec/renderer_spec.rb`**

```ruby
require 'rover'
require 'autonomous_rover'
require 'obstacle'
require 'environment'
require 'world'
require 'renderer'

RSpec.describe Renderer do
  let(:rover)       { Rover.new }
  let(:environment) { Environment.new(size: 3) }
  let(:world) do
    World.new(rover: rover, environment: environment, autonomous_rovers: [], obstacles: [])
  end
  subject(:renderer) { described_class.new(world: world) }

  describe '#render' do
    context 'when rover is at (0, 0) facing north' do
      it 'places ^ in the bottom-left cell' do
        rows = renderer.render.lines.map(&:strip)
        expect(rows[0]).to eq('· · ·')
        expect(rows[1]).to eq('· · ·')
        expect(rows[2]).to eq('^ · ·')
      end
    end

    context 'when rover faces east' do
      it 'shows > at the rover cell' do
        rover.turn_right
        expect(renderer.render.lines.map(&:strip).last).to eq('> · ·')
      end
    end

    context 'when rover faces south' do
      it 'shows v at the rover cell' do
        2.times { rover.turn_right }
        expect(renderer.render.lines.map(&:strip).last).to eq('v · ·')
      end
    end

    context 'when rover faces west' do
      it 'shows < at the rover cell' do
        rover.turn_left
        expect(renderer.render.lines.map(&:strip).last).to eq('< · ·')
      end
    end

    context 'when rover is at (1, 2) in a 3x3 grid' do
      it 'renders the glyph at the correct row and column' do
        rover.turn_right   # east
        rover.move_forward # (1, 0)
        rover.turn_left    # north
        rover.move_forward # (1, 1)
        rover.move_forward # (1, 2)
        rows = renderer.render.lines.map(&:strip)
        expect(rows[0]).to eq('· ^ ·')
      end
    end

    context 'when an autonomous rover is on the grid' do
      it 'renders o at the autonomous rover position' do
        world_with_ar = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [AutonomousRover.new(x: 2, y: 2)],
          obstacles:         []
        )
        rows = described_class.new(world: world_with_ar).render.lines.map(&:strip)
        expect(rows[0]).to eq('· · o')
      end
    end

    context 'when an obstacle is on the grid' do
      it 'renders # at the obstacle position' do
        world_with_obs = World.new(
          rover:             rover,
          environment:       environment,
          autonomous_rovers: [],
          obstacles:         [Obstacle.new(x: 1, y: 1)]
        )
        rows = described_class.new(world: world_with_obs).render.lines.map(&:strip)
        expect(rows[1]).to eq('· # ·')
      end
    end
  end
end
```

- [ ] **Step 2: Run the renderer spec and verify it fails**

```bash
bundle exec rspec spec/renderer_spec.rb
```

Expected: failures because `Renderer.new` still expects `rover:` and `environment:`

- [ ] **Step 3: Replace `lib/renderer.rb`**

```ruby
class Renderer
  def initialize(world:)
    @world = world
  end

  def render
    build_rows.join("\n")
  end

  private

  attr_reader :world

  def build_rows
    size = world.environment.size
    (0...size).map { |i| build_row(size - 1 - i) }
  end

  def build_row(y)
    size = world.environment.size
    (0...size).map { |x| cell_at(x, y) }.join(' ')
  end

  def cell_at(x, y)
    entity = world.entity_at(x, y)
    entity ? entity.glyph : '·'
  end
end
```

- [ ] **Step 4: Run the renderer spec and verify it passes**

```bash
bundle exec rspec spec/renderer_spec.rb
```

Expected: all examples pass

- [ ] **Step 5: Run the full suite to check for regressions**

```bash
bundle exec rspec
```

Expected: all examples pass

- [ ] **Step 6: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec
git add lib/renderer.rb spec/renderer_spec.rb
git commit -m "Refactor Renderer to take World; delegate cell rendering to entity glyphs"
```

---

## Task 7: CLI

**Files:**
- Modify: `lib/cli.rb`
- Modify: `spec/cli_spec.rb`

- [ ] **Step 1: Replace `spec/cli_spec.rb`**

```ruby
require 'rover'
require 'renderer'
require 'world'
require 'cli'

RSpec.describe CLI do
  let(:world)    { instance_double(World) }
  let(:renderer) { instance_double(Renderer) }
  let(:input)    { instance_double(IO) }
  subject(:cli)  { described_class.new(world: world, renderer: renderer, input: input) }

  describe 'key dispatch' do
    it 'sends move_player_forward to world when w is pressed' do
      expect(world).to receive(:move_player_forward)
      cli.send(:dispatch, 'w')
    end

    it 'sends move_player_backward to world when s is pressed' do
      expect(world).to receive(:move_player_backward)
      cli.send(:dispatch, 's')
    end

    it 'sends turn_player_left to world when a is pressed' do
      expect(world).to receive(:turn_player_left)
      cli.send(:dispatch, 'a')
    end

    it 'sends turn_player_right to world when d is pressed' do
      expect(world).to receive(:turn_player_right)
      cli.send(:dispatch, 'd')
    end

    it 'ignores unknown keys without messaging world' do
      expect(world).not_to receive(:move_player_forward)
      expect(world).not_to receive(:move_player_backward)
      expect(world).not_to receive(:turn_player_left)
      expect(world).not_to receive(:turn_player_right)
      cli.send(:dispatch, 'x')
    end
  end

  describe '#read_key' do
    it 'reads a single keypress from the injected input' do
      allow(input).to receive(:getch).and_return('w')
      expect(cli.send(:read_key)).to eq('w')
    end
  end

  describe '#run' do
    before { allow(cli).to receive(:display) }

    it 'calls world.tick after a recognized keypress' do
      allow(input).to receive(:getch).and_return('w', 'q')
      allow(world).to receive(:move_player_forward)
      expect(world).to receive(:tick).once
      cli.run
    end

    it 'calls world.tick after an unrecognized keypress' do
      allow(input).to receive(:getch).and_return('z', 'q')
      expect(world).to receive(:tick).once
      cli.run
    end

    it 'does not call world.tick when q is pressed' do
      allow(input).to receive(:getch).and_return('q')
      expect(world).not_to receive(:tick)
      cli.run
    end
  end
end
```

- [ ] **Step 2: Run the CLI spec and verify it fails**

```bash
bundle exec rspec spec/cli_spec.rb
```

Expected: failures because `CLI.new` still expects `rover:` and dispatches to rover

- [ ] **Step 3: Replace `lib/cli.rb`**

```ruby
require 'io/console'

class CLI
  COMMANDS = {
    'w' => :move_player_forward,
    's' => :move_player_backward,
    'a' => :turn_player_left,
    'd' => :turn_player_right
  }.freeze

  def initialize(world:, renderer:, input: $stdin)
    @world    = world
    @renderer = renderer
    @input    = input
  end

  def run
    loop do
      display
      key = read_key
      break if key == 'q'

      dispatch(key)
      world.tick
    end
  end

  private

  attr_reader :world, :renderer, :input

  def display
    system('clear')
    puts renderer.render
    puts status_line
  end

  def status_line
    world.rover.status
  end

  def read_key
    input.getch
  end

  def dispatch(key)
    command = COMMANDS[key]
    world.public_send(command) if command
  end
end
```

- [ ] **Step 4: Run the CLI spec and verify it passes**

```bash
bundle exec rspec spec/cli_spec.rb
```

Expected: all examples pass

- [ ] **Step 5: Run the full suite to check for regressions**

```bash
bundle exec rspec
```

Expected: all examples pass

- [ ] **Step 6: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec
git add lib/cli.rb spec/cli_spec.rb
git commit -m "Refactor CLI to dispatch through World and tick autonomous rovers each keypress"
```

---

## Task 8: bin/rover — wire up and random placement

**Files:**
- Modify: `bin/rover`

- [ ] **Step 1: Replace `bin/rover`**

```ruby
#!/usr/bin/env ruby

require_relative '../lib/navigation'
require_relative '../lib/null_constraint'
require_relative '../lib/rover'
require_relative '../lib/autonomous_rover'
require_relative '../lib/obstacle'
require_relative '../lib/environment'
require_relative '../lib/world'
require_relative '../lib/renderer'
require_relative '../lib/cli'

ROVER_COUNT    = 2
OBSTACLE_COUNT = 1

environment = Environment.new
rover       = Rover.new

taken = [rover.position]

autonomous_rovers = ROVER_COUNT.times.map do
  pos = loop do
    candidate = [rand(environment.size), rand(environment.size)]
    break candidate unless taken.include?(candidate)
  end
  taken << pos
  AutonomousRover.new(x: pos[0], y: pos[1])
end

obstacles = OBSTACLE_COUNT.times.map do
  pos = loop do
    candidate = [rand(environment.size), rand(environment.size)]
    break candidate unless taken.include?(candidate)
  end
  taken << pos
  Obstacle.new(x: pos[0], y: pos[1])
end

world    = World.new(rover: rover, environment: environment, autonomous_rovers: autonomous_rovers, obstacles: obstacles)
renderer = Renderer.new(world: world)
cli      = CLI.new(world: world, renderer: renderer)

cli.run
```

- [ ] **Step 2: Run the full test suite one final time**

```bash
bundle exec rspec
```

Expected: all examples pass, 0 failures

- [ ] **Step 3: Smoke test the app**

```bash
bundle exec bin/rover
```

Expected: terminal clears, 20×20 grid appears with `^` at bottom-left (player rover), two `o` glyphs (autonomous rovers) at random positions, one `#` (obstacle) at a random position. Status line reads `Position: (0, 0) | Facing: north`. WASD moves the player, `o` rovers move each keypress, walls and entities block movement, `q` quits.

- [ ] **Step 4: Commit**

```bash
bundle exec rubocop -A
bundle exec rubocop
bundle exec rspec
git add bin/rover
git commit -m "Wire up World, autonomous rovers, and obstacles in bin/rover entry point"
```
