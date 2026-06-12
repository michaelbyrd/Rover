require 'player_rover'
require 'autonomous_rover'
require 'obstacle'
require 'environment'
require 'world'
require 'renderer'

RSpec.describe Renderer do
  let(:rover)       { PlayerRover.new }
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
